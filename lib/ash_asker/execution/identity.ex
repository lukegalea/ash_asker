defmodule AshAsker.Execution.Identity do
  @moduledoc """
  Who an asker run executes as (`AshAgent.ExecutionIdentity`).

  The actor is never carried over from the caller: it is rebuilt from the principal's id in
  the row's tenant by the host (`AshAsker.Host.actor_for/2`), with whatever context its
  policies read built afresh, so a tool runs with exactly what the actor holds now.

  Only the asker agent (`AshAsker.agent_key/0`) may be started, and only by an actor the
  host names a principal for (`AshAsker.Host.principal_of/1`).
  """
  @behaviour AshAgent.ExecutionIdentity

  @impl true
  def principal_for(actor, _context), do: principal(actor)

  @impl true
  def actor_for(%{executing_principal: principal, organization_id: tenant})
      when is_binary(tenant) do
    case AshAgent.ExecutionIdentity.identity(principal) do
      {"person", id, _on_behalf_of, _agent} when is_binary(id) ->
        AshAsker.Host.current().actor_for(id, tenant)

      _other ->
        {:error, :not_a_person}
    end
  end

  def actor_for(_row), do: {:error, :no_tenant}

  @impl true
  def principal_of(actor), do: principal(actor)

  @impl true
  def run_principal(actor, %{key: key}, _context) do
    with {:ok, principal} <- principal(actor) do
      if key == AshAsker.agent_key(), do: {:ok, principal}, else: {:error, :no_start_grant}
    end
  end

  @impl true
  def requester_for(run), do: actor_for(run)

  defp principal(actor) do
    case AshAsker.Host.current().principal_of(actor) do
      {:ok, id} when is_binary(id) -> {:ok, %{type: :person, id: id}}
      _other -> {:error, :not_a_person}
    end
  end
end
