# Dotfiles

Personal macOS dotfiles managed with:

- Homebrew
- GNU Stow
- git-crypt
- Bash

The repository is designed around a few principles:

- Git is the single source of truth.
- Profiles describe _what_ should be installed.
- Bootstrap is the only profile-aware component.
- Runtime configuration is profile agnostic.
- Each script has a single responsibility.

---

# Repository Layout

```
.
├── bootstrap.sh
├── profiles/
├── stow/
├── macos/
└── scripts/
```

## profiles/

Contains everything specific to a machine profile.

```
profiles/
└── work/
    ├── Brewfile
    ├── stow.list
    └── secrets/
```

Each profile defines:

- Homebrew packages
- Stow packages
- Encrypted secrets

Changing profile only requires updating `.env`.

---

## stow/

Application-level dotfiles.

Each folder represents one package.

```
stow/
├── git/
├── ghostty/
├── nvim/
├── zsh/
└── work/
```

`work/` and `personal/` only contain profile-specific configuration.

---

## macos/

macOS configuration scripts.

Each file configures a single area of the operating system.

Examples:

- Finder
- Dock
- Keyboard
- Security

---

## scripts/

Automation scripts grouped by responsibility.

### common/

Shared utilities.

- doctor
- profile loading
- helper functions

### brew/

Everything related to Homebrew.

- install Homebrew
- install packages
- update packages
- sync Brewfile

### stow/

Manage symlinks and install secrets.

### security/

Unlock encrypted repository.

### macos/

Apply macOS settings.

---

# Bootstrap

```bash
cp .env.example .env

# Edit profile

./bootstrap.sh
```

Bootstrap performs:

1. Validate environment
2. Load profile
3. Install Homebrew
4. Unlock git-crypt
5. Install Brew packages
6. Stow dotfiles
7. Install secrets
8. Apply macOS defaults

---

# Daily Workflow

## Install a package

```bash
brew install fd
```

The brew wrapper automatically updates the profile Brewfile.

Review:

```bash
git diff
```

Commit the changes.

---

## Update packages

```bash
./scripts/brew/update.sh
```

This performs:

- brew update
- brew upgrade
- brew cleanup
- Brewfile sync

---

## Add a new application config

Create a new package.

```
stow/bat/
```

Add it to the profile.

```
profiles/work/stow.list
```

Run bootstrap again.

```bash
./bootstrap.sh
```

---

## Rotate secrets

Update files inside:

```
profiles/<profile>/secrets/
```

`git-crypt` encrypts them automatically.

Commit as usual.

---

# New Machine Setup

1. Install Bitwarden
2. Restore SSH key
3. Clone this repository
4. Restore GPG key
5. Copy `.env.example` to `.env`
6. Select profile
7. Run bootstrap

```
./bootstrap.sh
```

---

# Maintenance

## Homebrew

The Brewfile is the source of truth.

Any package install/uninstall should result in a Brewfile update before committing.

---

## Stow

Every application owns its own package.

Avoid creating shared or "common" packages.

---

## Secrets

SSH and GPG keys are **not** stored in this repository.

They are backed up in Bitwarden.

Application secrets live under:

```
profiles/<profile>/secrets/
```

and are encrypted with git-crypt.

---

# Philosophy

This repository intentionally avoids configuration management frameworks.

It uses only:

- Bash
- Homebrew
- GNU Stow
- git-crypt

Everything should be easy to understand, easy to debug, and require minimal maintenance.

## Roadmap

The following ideas are intentionally deferred to keep the repository simple. They should only be implemented when the added complexity is justified.

### Planned

- [ ] Create a `bin/dot` CLI wrapper
  - Provide a single entry point for common operations.
  - Internally dispatch to scripts under `scripts/`.
  - Example:
    ```bash
    dot bootstrap
    dot doctor
    dot update
    dot brew sync
    dot macos apply
    ```
  - This should only be introduced once the number of maintenance scripts grows large enough to justify another abstraction layer.

### Future Ideas

- [ ] Linux bootstrap support
  - Reuse the existing `stow/` packages.
  - Replace Homebrew/macOS setup with the appropriate package manager (e.g. `apt`, `dnf` or Homebrew on Linux).
  - Skip `macos/` configuration.

- [ ] Automatic Bitwarden integration
  - Restore secrets using the Bitwarden CLI (`bw`).
  - Reduce manual setup on a new machine.
  - SSH and GPG keys will continue to live outside this repository.

- [ ] Additional profiles
  - Add new profile directories under `profiles/`.
  - No changes should be required to the bootstrap logic.

- [ ] CI validation
  - Validate shell scripts with `shellcheck`.
  - Validate formatting with `shfmt`.
  - Verify that every package listed in `stow.list` exists.
  - Verify that every profile contains a valid `Brewfile`.

### Intentionally Not Included

The following are conscious design decisions to keep this repository maintainable:

- No Ansible
- No Nix
- No chezmoi
- No template engine
- No symlink generation logic outside GNU Stow
- No profile logic inside runtime configuration (`.zshrc`)
- No SSH or GPG private keys stored in Git
