defmodule AshAsker.Execution.Invocation do
  @moduledoc """
  A request to run an action that is not an in-loop read (`AshAgent.Invocation`). The
  asker is offered reads only, so a run that writes one has asked for something it was
  not offered; the row records that, in the run's tenant. Asker runs are evaluation runs
  (`mode: :eval`), so such a request is answered from the run's fixtures and never runs
  its target.
  """
  use Ash.Resource,
    domain: AshAsker.Execution,
    data_layer: AshPostgres.DataLayer,
    fragments: [AshAgent.Invocation]

  postgres do
    table("invocations")
    repo(fn _resource, _type -> Application.get_env(:ash_asker, :repo, AshAsker.Repo) end)
  end

  multitenancy do
    strategy(:attribute)
    attribute(:organization_id)
  end

  attributes do
    attribute(:organization_id, :uuid, allow_nil?: false, public?: true)
  end

  invocation do
    execution_identity(AshAsker.Execution.Identity)
    digest_key(AshAsker.Execution.DigestKey)
    authority(AshAsker.Execution.Authority)
    run(AshAsker.Execution.Run)
  end

  changes do
    change({AshAgent.Run.Changes.Wake, run: AshAsker.Execution.Run}, on: [:update])
  end
end
