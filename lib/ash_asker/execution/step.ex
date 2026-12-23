defmodule AshAsker.Execution.Step do
  @moduledoc """
  A run's journal (`AshAgent.Step`): one row per message, the model's turns with the
  tool calls they made, and each tool's result.
  """
  use Ash.Resource,
    domain: AshAsker.Execution,
    data_layer: AshPostgres.DataLayer,
    fragments: [AshAgent.Step]

  postgres do
    table("agent_steps")
    repo(fn _resource, _type -> Application.get_env(:ash_asker, :repo, AshAsker.Repo) end)
  end
end
