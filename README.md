# Home Manager

This is a standalone Home Manager configuration for `olivier` on `x86_64-linux`.
`flake-parts` composes the flake outputs, and `import-tree` discovers modules.
Home Manager still evaluates its own modules in the usual way.

## Layout

- `flake.nix`: external inputs and the flake-parts entry point.
- `flake-modules/`: recursively imported **flake-parts** modules. Home Manager
  configurations, package outputs, and formatter configuration belong here.
- `home.nix`: the shared home configuration and general package list.
- `modules/home/`: recursively imported **Home Manager** modules, such as
  Nushell, Jujutsu, and T3 Code. Every file here is enabled for this home.
- `flakes/`: independent package flakes. Each can have its own dependencies,
  lockfile, packages, and apps; the parent consumes them as local inputs.

Add a `.nix` file to the appropriate module directory to include it automatically.
Keep helper files outside these directories, or prefix their filename/directory
with `_` so import-tree ignores them. Flake-parts modules and Home Manager modules
have different options and must stay in their respective directories.

Nix only includes Git-tracked files in a Git-backed flake. Run `git add` on new
files before evaluating it (`git add --intent-to-add` also works).

## Build and apply

```sh
nix flake check
nix build '.#homeConfigurations.olivier.activationPackage'
home-manager switch --flake .#olivier
```

Format the flake and package modules with `nix fmt -- <files...>`.

## T3 Code

`flakes/t3code` packages the official GitHub nightly `.deb` release without
installing Debian packages on the host. It preserves the bundled Electron,
server, CLI, native Node modules, resource monitor, and desktop icons. Nix patches
the ELF interpreter/library paths; wrappers supply dynamically loaded libraries.
The desktop launcher clears `ELECTRON_RUN_AS_NODE`, while `t3` sets it to run
the bundled CLI. Electron's sandbox stays enabled.

Home Manager installs the application menu entry and registers both `t3code://`
and `t3code-dev://` handlers. The previous AppImage handler redirects to this
package. The commands are `t3code-desktop` for the desktop and `t3` for the CLI.
The desktop entry matches the Wayland app ID `com.t3tools.T3Code` and uses an
absolute icon path so docks can identify the window without an icon-theme cache.
Activation uses `xdg-mime` to set only the two T3 protocol defaults, preserving
the other associations in your existing, mutable `mimeapps.list` files.

```sh
# Build just the package through the parent flake.
nix build .#t3code

# Use the package flake independently.
nix run ./flakes/t3code
nix run ./flakes/t3code#t3 -- --version
```

The package declares x86_64 and aarch64 Linux support. Runtime testing was done
on x86_64 Linux; aarch64 requires a native machine or a configured remote builder.
The parent makes the package's nixpkgs input follow `nixpkgs-unstable` and reuses
its flake-parts input. The package's own lockfile applies when used independently.

## Updates

T3 Code is pinned by version and SHA256 hashes in `flakes/t3code/release.json`.
It does not change on every build. To select the newest nightly:

```sh
python3 flakes/t3code/update.py
nix build .#t3code
home-manager switch --flake .#olivier
```

Use `python3 flakes/t3code/update.py --tag v0.1.1-nightly.20261020.3411` to pin a
specific nightly. The script requires both Linux desktop assets and reads their
SHA256 digests from GitHub; Nix verifies the downloads. Review the manifest diff
before applying. Upgrade this package through Nix; the Debian desktop updater
is disabled because it cannot replace an immutable Nix installation.

Use `nix flake update <input-name>` for other dependencies. Preserve the explicit
Autolith and kache pins until intentionally upgrading them. Adding another package
flake follows the T3 Code pattern: put it under `flakes/`, declare a local input
with appropriate `follows`, and consume its package from a Home Manager module.

References: [Home Manager with flake-parts](https://nix-community.github.io/home-manager/nix-flakes/flake-parts.html),
[import-tree](https://github.com/denful/import-tree),
[T3 Code installation](https://github.com/pingdotgg/t3code/blob/main/docs/user/install.md),
[official releases](https://github.com/pingdotgg/t3code/releases).
