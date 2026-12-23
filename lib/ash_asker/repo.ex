defmodule AshAsker.Repo do
  @moduledoc """
  The repo the run machinery's tables live in when a host names none
  (`config :ash_asker, repo: MyApp.Repo`). The package's own tests use it; a host with a repo
  of its own sets that one and never starts this one.
  """
  use AshPostgres.Repo, otp_app: :ash_asker, warn_on_missing_ash_functions?: false

  @impl true
  def installed_extensions, do: ["ash-functions"]

  @impl true
  def min_pg_version, do: %Version{major: 16, minor: 0, patch: 0}
end
