# A library has no supervision tree of its own. The second host's tests need the repo the run
# machinery's tables live in, so the suite starts it and puts it in sandbox mode.
{:ok, _} = Application.ensure_all_started(:postgrex)
{:ok, _} = AshAsker.Repo.start_link()
Ecto.Adapters.SQL.Sandbox.mode(AshAsker.Repo, :manual)

ExUnit.start()
