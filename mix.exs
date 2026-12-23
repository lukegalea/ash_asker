defmodule AshAsker.MixProject do
  use Mix.Project

  @version "0.1.0"

  def project do
    [
      app: :ash_asker,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps(),
      description:
        "The ontology-only asker for Ash: competency questions answered by an agent that reads a model through its primary reads and cites source addresses.",
      package: [
        licenses: ["MIT"],
        files: ~w(lib mix.exs README.md CHANGELOG.md usage-rules.md LICENSE)
      ],
      docs: [main: "readme", extras: ["README.md", "CHANGELOG.md"]]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_env), do: ["lib"]

  defp deps do
    [
      {:ash, "~> 3.42"},
      {:jason, "~> 1.4"},
      # The address a record cites evidence in. Pinned: a git dependency with no ref
      # resolves to whatever its head is when a host fetches it.
      {:ash_provenance,
       github: "lukegalea/ash_provenance", ref: "0de973b389ad1997c519cf0a953fc96494840daa"},
      {:ex_doc, "~> 0.38", only: :dev, runtime: false}
    ]
  end
end
