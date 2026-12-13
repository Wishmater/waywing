# Waywing Agent Rules

## Configuration documentation

- **Regenerate `CONFIGURATION.md` whenever a configuration class changes.**
  After adding, removing, renaming or retyping any `@Config()` field, or
  changing its default or documentation comment, run this from the repository
  root and include the regenerated file in the change:

  ```sh
  flutter pub run config_gen:create_doc
  ```

  The command must run with the Flutter SDK on `PATH` (for example inside
  `nix develop`). Do not hand-edit `CONFIGURATION.md`; it is generated.

## Releasing

The version lives in `pubspec.yaml` only. `nix/version.nix` reads it at
evaluation time and every nix file imports that file; never hardcode a version
string in `nix/*.nix` or `flake.nix`.

A release is a version bump plus a lightweight git tag on the last commit of
`master`. There are no GitHub Releases and no `v` prefix: the tag is exactly
`0.0.21`. Tags are never moved or re-created; a fix ships as a new version.

When the user says "release" without naming a version, bump the last component
(`0.0.N` becomes `0.0.N+1`). A hotfix release is the same flow with a new patch
version. Say `release 0.1.0` to choose a version explicitly.

**"Release" is standing permission for this repository**: the release commit,
the push to `master` and the tag push are part of this documented flow and do
not need separate approval. It does not cover anything else.

### Release checklist

1. Start from a clean, synced `master`:
   `git status`, then `git pull --rebase`. Never include someone else's
   uncommitted work in the release.
2. Move the pending entries in `CHANGELOG.md` from
   `## [X.Y.Z] - Unreleased` to a dated heading, and add an empty section for
   the next version on top:

   ```md
   ## [0.0.23] - Unreleased

   ## [0.0.22] - 2026-12-13

   ### Fixed
   ...
   ```

3. Change the one `version:` line in `pubspec.yaml`. Nothing else in that file.
   If `wayland/build.zig.zon` changed since the last release, run
   `nix/update_wayland_deps` and commit the refreshed `nix/wayland-deps.nix`
   too; the app will not build offline with a stale hash.
4. Verify the release content before tagging:

   ```sh
   nix eval --raw .#waywing.version   # must print the new version
   nix build .#default                # the build NixOS actually uses
   ```

5. Commit only the release files as `chore: update version to X.Y.Z`.
6. Push to `master` and wait for the "Run Scripts and Commit Changes" workflow
   (`update_nix_build.yml`). If it pushed a commit, pull it: it regenerated
   `pubspec.lock.json` / `pubspecGitHashes.json` and the tag must include it.
7. Tag the final `master` commit and push the tag:

   ```sh
   git tag X.Y.Z
   git push origin X.Y.Z
   ```

A plain "release" stops here. To also deploy it on the user's machine, they say
so: in `/etc/nixos`, set
`waywing.url = "github:wishmater/waywing/X.Y.Z"`, run
`nix flake update waywing`, dry-build, then apply. That repository has its own
`AGENTS.md` (no rebuilds unless the user asks, and its private inputs need
different credentials for a user build versus root).

