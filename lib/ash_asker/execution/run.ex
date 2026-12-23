defmodule AshAsker.Execution.Run do
  @moduledoc """
  One asker run (`AshAgent.Run`): one question, asked of the pinned asker version, in one
  tenant. The run carries its tenant (`organization_id`), so the actor it executes as is
  rebuilt in that tenant from the grant rows (`AshAsker.Execution.Identity`).

  There is no job runner: `AshAsker` takes each step itself
  (`AshAgent.Run.Stepper.step/3`), so the resource has no `:step` trigger.
  """
  use Ash.Resource,
    domain: AshAsker.Execution,
    data_layer: AshPostgres.DataLayer,
    fragments: [AshAgent.Run]

  postgres do
    table("agent_runs")
    repo(fn _resource, _type -> Application.get_env(:ash_asker, :repo, AshAsker.Repo) end)
  end

  multitenancy do
    strategy(:attribute)
    attribute(:organization_id)
  end

  attributes do
    attribute(:organization_id, :uuid, allow_nil?: false, public?: true)
  end

  run do
    agent_version(AshAsker.Execution.AgentVersion)
    step(AshAsker.Execution.Step)
    invocation(AshAsker.Execution.Invocation)
    runtime(AshAsker.Execution.Runtime)
  end
end
