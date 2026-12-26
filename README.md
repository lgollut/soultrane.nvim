# soultrane.nvim

Personal Neovim configuration, tested with Neovim 0.13. The leader key is Space.

## Shortcuts

| Keys | Action |
| --- | --- |
| `Space ot` | Toggle the OpenCode terminal on the right |
| `Space o+` | Mention the current line or visual selection in OpenCode |
| `ga/` and `ga Space` | Convert the current word or selection to path/case or phrase case |
| `ga?` and `ga_` | Rename a symbol through the LSP to path/case or phrase case |
| `Space cs` in Visual mode | Save a uniquely named CodeSnap PNG to the Desktop |
| `Space mps`, `Space mpr`, `Space mpS` | Start, refresh or stop Markdown preview |

OpenCode v2 reads mentions from disk. Save edits first. All connected OpenCode terminals for the project receive the mention. Use the terminal for prompts and session controls.

## Maintenance

- Run `:Lazy restore` to use the locked plugin revisions. Run `:TSUpdate` after updating Tree-sitter.
- Check tool versions with `:Mason`. Mason also enables installed language servers outside the explicit server list. SourceKit uses Xcode through `xcrun`.
- For Android projects, the Kotlin language server workaround in `gradle/kotlin-lsp.gradle` is loaded through a symlink in `~/.gradle/init.d/`. It only applies to Kotlin LSP imports.
- Taxi needs the `taxi` CLI on PATH for aliases and balances. Conform formats time entries in Lua. Run `nvim --clean -l tests/tks_formatter.lua` from this directory to test alignment and preservation of comments, dates and entries.
