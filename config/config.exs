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
  config :ash_asker, :address,
    authority: "toollib.example",
    types: %{"tools" => "tool", "loans" => "loan"}

  config :ash_asker, :runtime,
    provider: :openrouter,
    model: "test/model",
    api_key_env: "ASH_ASKER_TEST_KEY",
    price: %{input: 0.15, output: 0.60}
end
