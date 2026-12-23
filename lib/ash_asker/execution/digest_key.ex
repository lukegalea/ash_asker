defmodule AshAsker.Execution.DigestKey do
  @moduledoc """
  The key invocation argument digests are taken under (`AshAgent.DigestKey`):
  `config :ash_asker, :digest_key`, or a fixed key for a local run.
  """
  @behaviour AshAgent.DigestKey

  @impl true
  def digest_key(_invocation),
    do: {:ok, Application.get_env(:ash_asker, :digest_key) || "ash-asker-digest-key"}
end
