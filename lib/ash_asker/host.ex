defmodule AshAsker.Host do
  @moduledoc """
  What an application supplies for the asker to run inside it. One host per VM, named by
  `config :ash_asker, host: MyApp.AskerHost`. Everything else the asker needs is its own:
  the run machinery (`AshAsker.Execution`, a domain the host adds to its `ash_domains`),
  the toolset, the evidence re-run, the address form (`config :ash_asker, :address`) and the
  model and its price (`config :ash_asker, :runtime`).

  The host also sets `config :ash_asker, repo: MyApp.Repo` (default `AshAsker.Repo`, the package's own, used by its tests), the repo the run machinery's
  tables live in. Its resources need the `AshAgent.Effects` extension with a declaration on
  every action the asker should be offered: a read with none is dropped from the toolset,
  and the lint (`AshAsker.Toolset.lint/4`) reports it as `no_effects_declaration`.

  The asker reads **as an actor the host declares**, through the host's own policies. A
  policy that hides data from that actor is a measured result, not an infrastructure error.
  """

  @typedoc "Where a question is asked: the tenant and anything else the host's actor needs."
  @type place :: %{required(:organization_id) => term(), optional(atom()) => term()}

  @doc "The OTP application the asker's records are read from; started before a live run."
  @callback otp_app() :: atom()

  @doc "The `AshOntology.Source` the overlay is generated from."
  @callback ontology_source() :: module()

  @doc "The overlay backing kind of a type that holds landed source rows: never offered."
  @callback landing_kind() :: String.t()

  @doc "The place of `tenant`, or why there is none."
  @callback place(tenant :: term()) :: {:ok, place()} | {:error, String.t()}

  @doc "Gives the asker its read on every type it may read, in `tenant`. Idempotent."
  @callback provision_asker(tenant :: term()) :: term()

  @doc "The actor the asker reads as in `place`, with whatever its policies read attached."
  @callback asker(place()) :: term()

  @doc "The actor with `id` in `tenant`, rebuilt afresh for a run."
  @callback actor_for(id :: String.t(), tenant :: term()) :: {:ok, term()} | {:error, term()}

  @doc "The id a run is started under for `actor`, or `:error` when it is not one."
  @callback principal_of(actor :: term()) :: {:ok, String.t()} | :error

  @doc "The host module named in config."
  @spec current() :: module()
  def current, do: Application.fetch_env!(:ash_asker, :host)
end
