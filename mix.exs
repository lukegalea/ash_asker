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
      # The run machinery: the toolset an agent run offers, its journal and its effects
      # declarations. Pinned to a merged commit.
      {:ash_agent,
       github: "lukegalea/ash_agent",
       ref: "737b3e789f2460f830c837b4de08119a76105660",
       override: true},
      # The packages above name these without a ref or with different tags; the overrides settle
      # the one pin each, as in the harness fixture.
      {:scoped_env, github: "lukegalea/scoped_env", tag: "v0.2.0", override: true},
      # The overlay the asker is built from: which types exist and what backs each.
      {:ash_ontology,
       github: "lukegalea/ash_ontology", ref: "fa39f81bc1c9b1fe0c613929cc8183d32f832e0a"},
      # The record an answer is written as (`AshAcceptance.AgentRun`).
      {:ash_acceptance,
       github: "lukegalea/ash_acceptance", ref: "abc4cf22015c5e3f3cdf62f737ece02ee53d4b41"},
      {:ash_postgres, "~> 2.16"},
      {:ash_ai, "~> 1.5"},
      # The address a record cites evidence in. Pinned: a git dependency with no ref
      # resolves to whatever its head is when a host fetches it.
      {:ash_provenance,
       github: "lukegalea/ash_provenance",
       ref: "0de973b389ad1997c519cf0a953fc96494840daa",
       override: true},
      {:ex_doc, "~> 0.38", only: :dev, runtime: false}
    ]
  end
end
