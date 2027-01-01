# Changelog

## Unreleased

- Lock ash 3.43.2, ash_json_api 1.9.0 and mint 1.12.2 for this repository's own builds, past their published
  advisories. The requirements in `mix.exs` are unchanged: a host takes the fixes in its own lock.
- A second host in the package's own tests (`AshAsker.Test.ShopHost`: its own tables, an actor
  that is a role on a struct, the procure-to-pay item id rule). It found that the text the model
  and the answer check show for a source key was always the first host's; both now follow the
  host's configured `parts` (`AshAsker.Address.key_shape/1`; the first host's text is unchanged).
- `AshAsker.Port.Command.run/2` takes a `:guard`, so a test with a stand-in model needs no
  approval variables.

- Second cut: `AshAsker.Host`, the run machinery (`AshAsker.Execution`), `AshAsker`
  (`prepare/3`, `ask/3`, the evidence re-run), `AshAsker.Overlay`, `AshAsker.Toolset`,
  `AshAsker.Command`, `AshAsker.Port.Command` and the two Mix tasks, moved up from the
  ash-coding-harness fixture. The run tables keep their names, so a host that already has them
  needs no migration.

- First cut: `AshAsker.Address` (with per-type id rules), `AshAsker.Answer`, `AshAsker.Spend` and
  `AshAsker.Port.Ask`, moved up from the ash-coding-harness fixture, which uses them as host one.
