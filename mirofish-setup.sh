#!/usr/bin/env bash
# ---------------------------------------------------------------
# MiroFish setup — run this on your OWN machine.
#
# Every step below was tested end-to-end in a cloud sandbox first,
# so the sequence and the gotchas are already worked out.
#
#   chmod +x mirofish-setup.sh
#   ./mirofish-setup.sh
#
# macOS / Linux / WSL. On Windows use WSL, not PowerShell.
#
# Zep API key: this script does NOT embed one. Either export
# ZEP_API_KEY before running, or paste it in when prompted below.
# Get a key at https://www.getzep.com (Zep Cloud only; self-hosted
# is rejected by the app).
# ---------------------------------------------------------------

set -euo pipefail

TARGET_DIR="${1:-$HOME/MiroFish}"

say()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m !  %s\033[0m\n' "$*"; }
die()  { printf '\033[1;31m x  %s\033[0m\n' "$*" >&2; exit 1; }

# ---------- 1. prerequisites ----------
say "Checking prerequisites"

command -v git >/dev/null || die "git not found. Install it and re-run."

command -v node >/dev/null || die "Node.js not found. Install Node 18+ from https://nodejs.org"
NODE_MAJOR=$(node -p "process.versions.node.split('.')[0]")
[ "$NODE_MAJOR" -ge 18 ] || die "Node $NODE_MAJOR found, but 18+ is required."
echo "    node $(node --version)"

PYBIN=""
for c in python3.12 python3.11 python3; do
  if command -v "$c" >/dev/null; then
    V=$("$c" -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null || echo "")
    case "$V" in 3.11|3.12) PYBIN="$c"; break ;; esac
  fi
done
[ -n "$PYBIN" ] || die "Need Python 3.11 or 3.12 (3.13+ will NOT work — camel-oasis pins older deps)."
echo "    $PYBIN $($PYBIN -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])')"

if ! command -v uv >/dev/null; then
  say "Installing uv (Python package manager)"
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
command -v uv >/dev/null || die "uv still not on PATH. Add \$HOME/.local/bin to PATH and re-run."
echo "    uv $(uv --version | awk '{print $2}')"

# ---------- 2. disk space ----------
say "Checking disk space"
# The backend pulls torch + CUDA wheels: ~7GB installed.
AVAIL_KB=$(df -Pk "$(dirname "$TARGET_DIR")" | awk 'NR==2{print $4}')
AVAIL_GB=$((AVAIL_KB / 1024 / 1024))
echo "    ${AVAIL_GB}GB available"
[ "$AVAIL_GB" -ge 12 ] || warn "Under 12GB free. The backend needs ~7GB installed plus download cache."

# ---------- 3. clone ----------
if [ -d "$TARGET_DIR/.git" ]; then
  say "Repo already present at $TARGET_DIR — pulling latest"
  git -C "$TARGET_DIR" pull --ff-only || warn "Pull failed; continuing with existing checkout."
else
  say "Cloning MiroFish into $TARGET_DIR"
  git clone https://github.com/666ghj/MiroFish.git "$TARGET_DIR"
fi
cd "$TARGET_DIR"

# ---------- 4. .env ----------
say "Writing .env"

if [ -f .env ] && grep -q "^LLM_API_KEY=sk\|^LLM_API_KEY=[a-zA-Z0-9]" .env 2>/dev/null; then
  warn ".env already has an LLM key — leaving it alone."
else
  printf '\nPaste your LLM API key (OpenAI sk-... or Alibaba Bailian), then press Enter.\n'
  printf 'Leave blank to fill it in manually later: '
  # `|| true`: on EOF (piped stdin, Ctrl-D) read returns 1, which under
  # `set -e` would abort the script silently right after the clone.
  LLM_KEY=""; read -r LLM_KEY || true

  if [[ "$LLM_KEY" == sk-* ]]; then
    BASE_URL="https://api.openai.com/v1"; MODEL="gpt-4o"
  elif [ -n "$LLM_KEY" ]; then
    BASE_URL="https://dashscope.aliyuncs.com/compatible-mode/v1"; MODEL="qwen-plus"
  else
    LLM_KEY="PASTE_YOUR_LLM_KEY_HERE"
    BASE_URL="https://api.openai.com/v1"; MODEL="gpt-4o"
  fi

  ZEP_KEY="${ZEP_API_KEY:-}"
  if [ -z "$ZEP_KEY" ]; then
    printf '\nPaste your Zep Cloud API key (get one at https://www.getzep.com), then press Enter.\n'
    printf 'Leave blank to fill it in manually later: '
    read -r ZEP_KEY || true
    [ -n "$ZEP_KEY" ] || ZEP_KEY="PASTE_YOUR_ZEP_KEY_HERE"
  fi

  cat > .env <<ENVEOF
# LLM API (any OpenAI-SDK-compatible endpoint)
LLM_API_KEY=${LLM_KEY}
LLM_BASE_URL=${BASE_URL}
LLM_MODEL_NAME=${MODEL}

# Zep memory graph — required. Zep Cloud only; self-hosted is rejected by the app.
ZEP_API_KEY=${ZEP_KEY}

# Cost guard. Each round runs an LLM call across many agents.
# The app's own UI quotes ~\$5 per simulation. Keep this low at first.
OASIS_DEFAULT_MAX_ROUNDS=10

# Optional second "boost" model. Must be ABSENT (not blank) if unused —
# leave these commented out.
# LLM_BOOST_API_KEY=
# LLM_BOOST_BASE_URL=
# LLM_BOOST_MODEL_NAME=
ENVEOF
  chmod 600 .env
  echo "    .env written (permissions 600)"
fi

# ---------- 5. dependencies ----------
say "Installing dependencies — the backend is ~7GB, expect 5-15 minutes"
npm run setup

# UV_HTTP_TIMEOUT: the default 30s times out on the 858MB torch wheel.
say "Installing Python backend"
UV_HTTP_TIMEOUT=180 bash -c 'cd backend && uv sync'

# ---------- 6. verify ----------
say "Verifying"
cd backend
# Load app/config.py directly rather than 'from app.config import Config':
# the latter executes app/__init__.py, which imports flask + openai, so a
# partially-failed backend install makes this step die with an unrelated
# ModuleNotFoundError instead of reporting your config.
uv run python -c "
import importlib.util
spec = importlib.util.spec_from_file_location('mirofish_config', 'app/config.py')
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
Config = m.Config
errs = Config.validate()
print('  config:', 'OK' if not errs else errs)
print('  model :', Config.LLM_MODEL_NAME, '@', Config.LLM_BASE_URL)
print('  rounds:', Config.OASIS_DEFAULT_MAX_ROUNDS)
for label, val in (('LLM', Config.LLM_API_KEY), ('Zep', Config.ZEP_API_KEY)):
    if 'PASTE_YOUR' in (val or ''):
        print('  NOTE  : %s key is still a placeholder — edit .env before running.' % label)
"
cd ..

# ---------- 7. done ----------
say "Done"
cat <<'DONEEOF'

Start it with:

    npm run dev

Then open http://localhost:3000 in your browser.
The UI defaults to Chinese — the switcher is top-right.

Backend runs on :5001, frontend on :3000. Ctrl-C stops both.

One thing worth knowing: the config check passes as long as the keys are
non-empty, so the app will start up looking healthy even with a bad key and
only fail on the first real API call. If a simulation dies immediately,
suspect the key before you suspect the install.

DONEEOF
