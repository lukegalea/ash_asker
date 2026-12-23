import Config

# A host names how its records cite a row and which model the asker calls:
#
#     config :ash_asker, :address,
#       authority: "example.invalid",
#       types: %{"orders" => "order"}
#
#     config :ash_asker, :runtime,
#       provider: :openrouter,
#       model: "...",
#       api_key_env: "OPENROUTER_API_KEY",
#       price: %{input: 0.15, output: 0.60}
# Codepoints is how SQL counts length, so validation agrees with the data layer. Ash reads it
# when the run machinery's resources compile.
config :ash, default_string_length_count: :codepoints

if config_env() == :test do
  # The package's tests are the second host: its own tables, its own actor
  # (`AshAsker.Test.ShopHost`), the run machinery on the package's repo.
  config :ash_asker,
    ecto_repos: [AshAsker.Repo],
    ash_domains: [AshAsker.Execution, AshAsker.Test.Shop],
    host: AshAsker.Test.ShopHost

  config :ash_asker, AshAsker.Repo, priv: "priv/test_repo"

  config :logger, level: :warning

  config :ash_asker, :address,
    authority: "toollib.example",
    types: %{"tools" => "tool", "loans" => "loan"}

  config :ash_asker, :runtime,
    provider: :openrouter,
    model: "test/model",
    api_key_env: "ASH_ASKER_TEST_KEY",
    price: %{input: 0.15, output: 0.60},
    # No test reaches a provider: every step calls the scripted model.
    req_llm: AshAsker.Test.ScriptedModel
end
