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
