# AshAsker

The ontology-only asker for Ash. A competency question is put to an agent that can read a model
only through its primary read actions. The agent answers with a value and the source addresses it
rests on, or with a typed gap. The answer is recorded as an `AshAcceptance.AgentRun`, never graded
here.

What it holds:

- `AshAsker.Host`: the behaviour an application implements to be asked of: its ontology source,
  its landing kind, the place of a tenant, the actor the asker reads as, and how a run's actor is
  rebuilt. Named by `config :ash_asker, host: MyApp.AskerHost`.
- `AshAsker.Execution`: the run machinery as an Ash domain (run, step, invocation, agent
  version, authority, identity, digest key and the model runtime). Its tables live in the host's
  repo (`config :ash_asker, repo: MyApp.Repo`). The host adds the domain to its `ash_domains` and
  runs `mix ash.codegen`.
- `AshAsker`: `prepare/3` (the toolset from the ontology overlay), `ask/3` (one question, one
  recorded run) and the evidence re-run, so a cited key is checked against what the reads returned.
- `AshAsker.Overlay`, `AshAsker.Toolset`: which types are offered, and the lint that says why a
  type was dropped.
- `AshAsker.Address`: the address a record cites, `https://<authority>/<slice>/<type>/<id>`, built
  on a source's own keys. A host names its key parts and, per type, how the id is made
  (`:composite`, the sorted pairs, or `{:join, [pair, ...], separator}`).
- `AshAsker.Answer`: the answer type. An answer cites at least one source key, or is a gap.
- `AshAsker.Spend`: what a live run may cost, and the approval and key checks that stop it before
  any model call.
- `AshAsker.Port.Ask` and `AshAsker.Port.Command`: the `ask` verb of a port that is graded from
  outside (the call decoded, the question filled from a wording table, a time limit, the record
  printed as `{answer, evidence}`, the errors as exit codes 2, 4 and 1), and
  `mix ash_asker.port.ask`.
- `mix ash_asker.ask`: a batch of questions, one record each.

The asker reads **as an actor the host declares**, through the host's own policies. Its resources
need the `AshAgent.Effects` extension with a declaration on each read it should be offered; a
read with none is dropped from the toolset and the lint reports `no_effects_declaration`.

The package's tests are the proof that a second host works: `test/second_host_test.exs` asks one
question through the port command of an application with its own tables, its own actor and the
procure-to-pay id rule, with a scripted stand-in for the model. They keep the run machinery's
tables in a Postgres database (`PGPORT`, `DB_HOST`, `DB_USER`, `DB_PASSWORD`,
`ASH_ASKER_DATABASE`); `mix test` creates and migrates it, and `mix ash.codegen --check` keeps
the test migrations in step with the resources.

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

```elixir
config :ash_asker, host: MyApp.AskerHost, repo: MyApp.Repo
config :ash, default_string_length_count: :codepoints
```

A live run needs the owner's approval for the cloud provider (`HARNESS_CLOUD_APPROVED` names it)
and the key in the variable `api_key_env` names. Without them nothing is called.

## License

MIT.
