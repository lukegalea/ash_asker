# Changelog

## Unreleased

- Second cut: `AshAsker.Host`, the run machinery (`AshAsker.Execution`), `AshAsker`
  (`prepare/3`, `ask/3`, the evidence re-run), `AshAsker.Overlay`, `AshAsker.Toolset`,
  `AshAsker.Command`, `AshAsker.Port.Command` and the two Mix tasks, moved up from the
  ash-coding-harness fixture. The run tables keep their names, so a host that already has them
  needs no migration.

- First cut: `AshAsker.Address` (with per-type id rules), `AshAsker.Answer`, `AshAsker.Spend` and
  `AshAsker.Port.Ask`, moved up from the ash-coding-harness fixture, which uses them as host one.
