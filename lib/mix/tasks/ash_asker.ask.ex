defmodule Mix.Tasks.AshAsker.Ask do
  @shortdoc "Asks competency questions of a host through the ontology-only asker"

  @moduledoc """
  Asks each question of a JSON Lines file through the asker (`AshAsker`) and writes
  one `AshAcceptance.AgentRun` JSON per question.

      mix ash_asker.ask --questions QUESTIONS.jsonl --out DIR --tenant ID --slice SLICE_ID [--max-cost-usd 1.00]

  The model is the one `config :ash_asker, :runtime` names, reached
  through OpenRouter. Before anything else the task prints the cost bound and the cap,
  then refuses unless:

    * the bound is within the cap (`--max-cost-usd`, default $1.00);
    * `HARNESS_CLOUD_APPROVED` names `openrouter`, the owner's approval for a cloud call;
    * `OPENROUTER_API_KEY` is set.

  A refusal starts nothing, writes nothing and calls no model.

  `--tenant ID` is a tenant that already holds the landed and projected rows, and `--slice` is
  the id of the data slice it holds: every address a record cites is under
  `https://<authority>/<slice>` (`config :ash_asker, :address`). The host's own tasks may make
  a tenant first (`AshAsker.Command.run/2` takes a `:bootstrap`).
  See `AshAsker.Command` for the files written.
  """

  use Mix.Task

  @requirements ["app.config"]

  @impl Mix.Task
  def run(argv) do
    case AshAsker.Command.run(argv, shell: fn line -> Mix.shell().info(line) end) do
      {:ok, summary} ->
        Mix.shell().info(
          "asked #{Enum.count(summary["questions"], & &1["asked"])} question(s); " <>
            "spent $#{AshAsker.Spend.format(summary["usd"])}"
        )

      {:error, message} ->
        Mix.raise(message)
    end
  end
end
