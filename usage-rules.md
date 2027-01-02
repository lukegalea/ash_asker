# Rules for working with AshAsker

- An answer cites. A value that is not a gap and not empty names at least one source key; the
  record writes each key as an address (`AshAsker.Address`). Never cite a surrogate id.
- A host names its address types and, where the source's keys are not the landing key, its key
  parts and per-type id rules. A key that lacks a pair its rule names has no address.
- The application is one module implementing `AshAsker.Host`, named with
  `config :ash_asker, host: MyApp.AskerHost`; nothing runs without it. Also set
  `config :ash_asker, :address` (the address form) and `config :ash_asker, :runtime` (the
  model and its price).
- A live run is never started without the owner's approval and the key (`AshAsker.Spend.guard/0`).
- A failed or timed-out run prints a null answer with a gap and exit 0, never a guess.
- The asker reads as the actor the host declares, through the host's policies. A policy that
  hides data from that actor is a measured result, not an infrastructure error.
- A resource the asker should read carries an `AshAgent.Effects` declaration on its primary
  read. Without one the toolset drops it (`no_effects_declaration` in the lint).
- The run machinery's tables live in the host's repo. Add `AshAsker.Execution` to the host's
  `ash_domains`, set `config :ash_asker, repo: ...`, and run `mix ash.codegen`.
