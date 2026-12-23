# AshAsker

The ontology-only asker for Ash. A competency question is put to an agent that can read a model
only through its primary read actions. The agent answers with a value and the source addresses it
rests on, or with a typed gap. The answer is recorded as an `AshAcceptance.AgentRun`, never graded
here.

This first cut holds the parts that need no running application:

- `AshAsker.Address`: the address a record cites, `https://<authority>/<slice>/<type>/<id>`, built
  on a source's own keys. A host names its key parts and, per type, how the id is made
  (`:composite`, the sorted pairs, or `{:join, [pair, ...], separator}`).
- `AshAsker.Answer`: the answer type. An answer cites at least one source key, or is a gap.
- `AshAsker.Spend`: what a live run may cost, and the approval and key checks that stop it before
  any model call.
- `AshAsker.Port.Ask`: the `ask` verb of a port that is graded from outside (the call decoded, the
  question filled from a wording table, the record printed as `{answer, evidence}`, the errors as
  exit codes 2, 4 and 1).

The agent run, the toolset and the evidence re-run follow in later cuts, behind one host behaviour.

## Configuration

```elixir
config :ash_asker, :address,
  authority: "example.invalid",
  types: %{"orders" => "order"},
  # optional: the key's pair names, in order, and each type's id rule
  parts: ["stream", "document", "item"],
  ids: %{"order" => {:join, ["document", "item"], "_"}}

config :ash_asker, :runtime,
  provider: :openrouter,
  model: "provider/model",
  api_key_env: "OPENROUTER_API_KEY",
  price: %{input: 0.15, output: 0.60}
```

A live run needs the owner's approval for the cloud provider (`HARNESS_CLOUD_APPROVED` names it)
and the key in the variable `api_key_env` names. Without them nothing is called.

## License

MIT.
