defmodule AshAsker.Execution.AgentVersion do
  @moduledoc """
  One immutable version of the asker agent (`AshAgent.AgentVersion`): its instructions,
  model profile, toolset and limits. `AshAsker` registers the version an overlay
  gives and publishes it; the same content registered again is the same version.
  Publishing retires the earlier versions of the key.
  """
  use Ash.Resource,
    domain: AshAsker.Execution,
    data_layer: AshPostgres.DataLayer,
    fragments: [AshAgent.AgentVersion]

  postgres do
    table("agent_versions")
    repo(fn _resource, _type -> Application.get_env(:ash_asker, :repo, AshAsker.Repo) end)
  end

  changes do
    change(AshAgent.AgentVersion.Changes.RetireSuperseded,
      on: [:update],
      where: action_is(:apply_publish)
    )
  end
end
