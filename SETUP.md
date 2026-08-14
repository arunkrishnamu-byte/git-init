# Windows Setup Guide

Getting Git working on a fresh Windows machine, start to finish.

## 1. Install Git

Download the official installer from <https://git-scm.com/download/win>. It
bundles the `git` command, **Git Bash** (a terminal), and **Git Credential
Manager** (the auth popup).

Run the `.exe`. The defaults are fine for a beginner — click **Next** through
everything. Three screens worth a glance:

| Screen              | Pick                                                          | Why                                        |
| ------------------- | ------------------------------------------------------------ | ------------------------------------------ |
| Default editor      | Nano or VS Code                                              | The default (Vim) traps beginners.         |
| Adjusting your PATH | "Git from the command line and also from 3rd-party software" | Makes `git` work in CMD & PowerShell too.  |
| Credential helper   | Git Credential Manager                                       | The browser-login popup that handles auth. |

## 2. Verify

Open a **new** terminal and run:

```bash
git --version
```

Seeing a version (e.g. `git version 2.47.0.windows.1`) means it worked.
`'git' is not recognized` usually means you need a freshly opened terminal
(PATH changes only apply to new windows).

Note: you may already have Git if you installed VS Code or GitHub Desktop, so
run `git --version` before downloading anything.

## 3. Set your identity

Git stamps your name/email on every commit:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Use the same email as your GitHub account so commits link to your profile.

## 4. Authentication

GitHub does **not** accept your website password over HTTPS (removed in 2021).

- **Easiest:** the first `git push` opens a browser popup — sign in once and
  Windows remembers it forever via Credential Manager.
- **Fallback:** create a Personal Access Token (GitHub → Settings → Developer
  settings → Personal access tokens → Tokens (classic), `repo` scope) and paste
  the **token** when `git push` asks for a password.

A token is a password — never commit it or share it. Auth only happens at
`push`/`pull` time, not at `add` or `commit`.

If you see `Authentication failed` mentioning "password authentication was
removed", that means wrong *credential type*, not wrong password — use the
browser popup or a token.
