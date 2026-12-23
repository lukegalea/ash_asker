import Config

# The tests' own database, on whatever Postgres PGPORT names. The name comes from the
# environment so several checkouts can share one cluster.
if config_env() == :test do
  config :ash_asker, AshAsker.Repo,
    username: System.get_env("DB_USER", "postgres"),
    password: System.get_env("DB_PASSWORD"),
    hostname: System.get_env("DB_HOST", "127.0.0.1"),
    port: String.to_integer(System.get_env("PGPORT", "5432")),
    database: System.get_env("ASH_ASKER_DATABASE", "ash_asker_test"),
    pool: Ecto.Adapters.SQL.Sandbox,
    pool_size: String.to_integer(System.get_env("ASH_ASKER_POOL_SIZE", "5"))
end
