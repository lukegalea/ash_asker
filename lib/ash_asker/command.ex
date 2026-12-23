defmodule AshAsker.Command do
  @moduledoc """
  What `mix ash_asker.ask` does, as a function the tests call.

  The order is the point: the questions are read and the cost bound is printed, then the
  cap and the guard (`AshAsker.Spend.guard/0`, or the `:guard` a test passes) are
  checked, and only then is the application started, a row written or a model called. A
  refusal leaves no run and no output behind.

  Questions come one per line of a JSON Lines file, each `{"id": ..., "text": ...}` with
  the text already realised (a line whose text still holds a `{slot}` is refused). Other
  fields of a line are ignored, so a CQ set's draws can be passed as they are.

  Every address a record cites is under the slice's base, `https://<authority>/<slice>`
  (`AshAsker.Address`): `--slice`, or `seed-<N>` for the sample data of `--seed N`.
  A `--tenant` holds data the task did not load, so it needs `--slice`.

  Output, in the `--out` directory: `<question id>.json`, one `AshAcceptance.AgentRun`
  each; `overlay.json`, the regenerated overlay the asker was built from; and
  `ask.json`, the summary (version, overlay digest, each question's run and record
  digest, tokens used and what they cost).
  """

  alias AshAsker.Spend
  alias AshAsker.Overlay

  @switches [
    questions: :string,
    out: :string,
    tenant: :string,
    slice: :string,
    max_cost_usd: :float
  ]
  @default_cap 1.0

  @doc """
  Runs the command for `argv`. `opts`: `:guard` (default `AshAsker.Spend.guard/0`),
  `:shell` (a function given each line to print, default `IO.puts/1`), and `:bootstrap`, a
  function returning `{:ok, %{tenant: id, slice: id}}` that makes the tenant when `--tenant`
  and `--slice` are not given (a host's sample data). It runs after the cap and the guard,
  so a refusal still writes nothing. Returns `{:ok, summary}` or `{:error, message}`.
  """
  @spec run([String.t()], keyword()) :: {:ok, map()} | {:error, String.t()}
  def run(argv, opts \\ []) do
    guard = Keyword.get(opts, :guard, &Spend.guard/0)
    shell = Keyword.get(opts, :shell, &IO.puts/1)

    with {:ok, args} <- parse(argv, Keyword.has_key?(opts, :bootstrap)),
         {:ok, questions} <- questions(args.questions),
         estimate = Spend.estimate(length(questions), AshAsker.limits()["token_budget"]),
         :ok <- shell.(Spend.describe(estimate, args.cap)),
         :ok <- within_cap(estimate, args.cap),
         :ok <- guard.() do
      {:ok, _apps} = Application.ensure_all_started(AshAsker.Host.current().otp_app())
      ask_all(args, questions, shell, Keyword.get(opts, :bootstrap))
    end
  end

  defp parse(argv, bootstrap?) do
    case OptionParser.parse(argv, strict: @switches) do
      {opts, [], []} ->
        cond do
          is_nil(opts[:questions]) ->
            {:error, "--questions FILE is required"}

          is_nil(opts[:out]) ->
            {:error, "--out DIR is required"}

          is_nil(opts[:tenant]) and not bootstrap? ->
            {:error, "--tenant ID is required"}

          is_nil(opts[:slice]) and not bootstrap? ->
            {:error, "--slice SLICE_ID is required"}

          is_nil(opts[:tenant]) != is_nil(opts[:slice]) ->
            {:error, "give --tenant and --slice together"}

          true ->
            {:ok, opts |> Map.new() |> defaults()}
        end

      {_opts, rest, invalid} ->
        {:error, "unknown arguments: #{inspect(rest ++ Enum.map(invalid, &elem(&1, 0)))}"}
    end
  end

  defp defaults(args) do
    args
    |> Map.put(:cap, args[:max_cost_usd] || @default_cap)
  end

  @doc "The questions of a JSON Lines file, or what is wrong with it."
  @spec questions(Path.t()) :: {:ok, [map()]} | {:error, String.t()}
  def questions(path) do
    with {:ok, text} <- read(path) do
      text
      |> String.split("\n", trim: true)
      |> Enum.with_index(1)
      |> Enum.reduce_while({:ok, []}, fn {line, n}, {:ok, acc} ->
        case question(line) do
          {:ok, q} -> {:cont, {:ok, [q | acc]}}
          {:error, why} -> {:halt, {:error, "#{path}:#{n}: #{why}"}}
        end
      end)
      |> case do
        {:ok, []} -> {:error, "#{path} holds no question"}
        {:ok, qs} -> unique(Enum.reverse(qs), path)
        error -> error
      end
    end
  end

  defp read(path) do
    case File.read(path) do
      {:ok, text} -> {:ok, text}
      {:error, reason} -> {:error, "cannot read #{path}: #{:file.format_error(reason)}"}
    end
  end

  defp question(line) do
    case Jason.decode(line) do
      {:ok, %{"id" => id, "text" => text}} when is_binary(id) and is_binary(text) ->
        cond do
          not String.match?(id, ~r/^[a-z0-9]+(-[a-z0-9]+)*$/) ->
            {:error, "id #{inspect(id)} is not a CQ id"}

          String.match?(text, ~r/\{[a-z][a-z0-9_]*\}/) ->
            {:error, "the text of #{id} still holds a slot; pass the realised question"}

          true ->
            {:ok, %{"id" => id, "text" => text}}
        end

      {:ok, _other} ->
        {:error, ~s(a line needs a string "id" and a string "text")}

      {:error, _} ->
        {:error, "not JSON"}
    end
  end

  defp unique(questions, path) do
    case questions |> Enum.frequencies_by(& &1["id"]) |> Enum.filter(&(elem(&1, 1) > 1)) do
      [] -> {:ok, questions}
      [{id, _} | _] -> {:error, "#{path}: #{id} appears more than once"}
    end
  end

  defp within_cap(estimate, cap) do
    if estimate.usd <= cap,
      do: :ok,
      else:
        {:error,
         "refused: the questions could cost up to $#{Spend.format(estimate.usd)}, " <>
           "over the cap of $#{Spend.format(cap)}; nothing was called"}
  end

  # --- the live part ----------------------------------------------------------

  defp ask_all(args, questions, shell, bootstrap) do
    with {:ok, args} <- ensure_tenant(args, bootstrap),
         {:ok, place} <- place(args) do
      ask_in(place, args, questions, shell)
    end
  end

  defp ensure_tenant(%{tenant: _} = args, _bootstrap), do: {:ok, args}

  defp ensure_tenant(args, bootstrap) do
    with {:ok, made} <- bootstrap.(), do: {:ok, Map.merge(args, made)}
  end

  defp ask_in(place, args, questions, shell) do
    document = Overlay.regenerate()

    case AshAsker.prepare(place, document, slice: args.slice) do
      {:ok, setup} ->
        File.mkdir_p!(args.out)
        File.write!(Path.join(args.out, "overlay.json"), Overlay.encode(document))
        {asked, spent} = each(questions, setup, args, shell)
        summary = summary(setup, place, asked, spent, args.cap)
        File.write!(Path.join(args.out, "ask.json"), Jason.encode!(summary, pretty: true))
        {:ok, summary}

      {:error, reason} ->
        {:error, "the asker cannot be built: #{inspect(reason)}"}
    end
  end

  defp each(questions, setup, args, shell) do
    Enum.reduce(questions, {[], %{input: 0, output: 0}}, fn question, {asked, spent} ->
      if Spend.usd(spent.input, spent.output) >= args.cap do
        shell.("#{question["id"]}: not asked, the cap is reached")
        {[%{"id" => question["id"], "asked" => false} | asked], spent}
      else
        {record, run} =
          AshAsker.ask(setup, question, before_step: &under_cap(&1, spent, args.cap))

        json = AshAcceptance.AgentRun.to_json(record)

        File.write!(
          Path.join(args.out, "#{question["id"]}.json"),
          Jason.encode!(json, pretty: true)
        )

        used = AshAsker.usage(run)
        shell.("#{question["id"]}: #{record.status}")

        entry = %{
          "id" => question["id"],
          "asked" => true,
          "run_id" => record.id,
          "status" => record.status,
          "record_sha256" => AshAcceptance.AgentRun.digest(record),
          "tokens" => %{"input" => used.input, "output" => used.output}
        }

        {[entry | asked], %{input: spent.input + used.input, output: spent.output + used.output}}
      end
    end)
    |> then(fn {asked, spent} -> {Enum.reverse(asked), spent} end)
  end

  defp under_cap(run, spent, cap) do
    used = AshAsker.usage(run)

    if Spend.usd(spent.input + used.input, spent.output + used.output) >= cap,
      do: {:stop, :cap},
      else: :ok
  end

  defp summary(setup, place, asked, spent, cap) do
    %{
      "agent" => AshAsker.agent_key(),
      "version" => setup.version.version,
      "version_content_sha256" => setup.version.content_hash,
      "overlay_digest" => setup.document["digest"],
      "model" => Spend.model(),
      "tenant" => place.organization_id,
      "address_base" => setup.base,
      "questions" => asked,
      "tokens" => %{"input" => spent.input, "output" => spent.output},
      "usd" => Spend.usd(spent.input, spent.output),
      "cap_usd" => cap
    }
  end

  defp place(%{tenant: tenant}), do: AshAsker.Host.current().place(tenant)
end
