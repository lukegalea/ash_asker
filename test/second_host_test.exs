defmodule AshAsker.SecondHostTest do
  @moduledoc """
  The package asked of by an application that is not the harness's fixture: its own tables
  (`second_host_lines`), its own actor (a role on a struct, no grant model), no landing
  type, and the procure-to-pay id rule for an item. Nothing here is the fixture's; the only
  shared part is `AshAsker`.
  """
  use AshAsker.DataCase

  alias AshAsker.Overlay
  alias AshAsker.Port.Command
  alias AshAsker.Test.{Clerk, ScriptedModel, Shop}

  @wording %{"PO-1.01" => "How many order lines are for the sku {sku}?"}

  defp reads(sku) do
    {:tools,
     [
       {"call-1", "line_read",
        %{
          "input" => %{},
          "filter" => %{"field" => "sku", "operator" => "eq", "value" => sku},
          "limit" => 50
        }}
     ]}
  end

  defp answering(value, refs),
    do: {:text, Jason.encode!(%{"answer" => value, "refs" => refs, "gap" => nil})}

  defp ask(tenant, slice, params) do
    Command.run(
      ["--tenant", tenant, "--slice", slice, "PO-1.01", Jason.encode!(params)],
      wording: @wording,
      guard: fn -> :ok end
    )
  end

  test "the overlay offers the host's one type and the toolset reads it as the asker" do
    {:ok, types} = Overlay.question_types(Overlay.regenerate())
    assert types == [Shop.Line]

    asker = AshAsker.Host.current().asker(%{organization_id: "t"})
    assert %Clerk{role: :asker} = asker

    toolset = AshAsker.Toolset.toolset(asker, "t", types)
    assert Enum.map(toolset.extra_tools, fn {tool, _} -> tool.name end) == ["line_read"]
  end

  test "what the model is told a key looks like is the host's key, not another host's" do
    assert AshAsker.Address.key_shape() == "stream=..;document=..;item=.."

    instructions = Overlay.instructions(Overlay.regenerate())
    assert instructions =~ ~s("stream=...;document=...;item=...")
    refute instructions =~ "external_id"

    assert {:error, message} =
             AshAsker.Answer.check(%{"answer" => 1, "refs" => ["nope"], "gap" => nil})

    assert message =~ "(stream=..;document=..;item=..)"
  end

  test "a question through the port is answered with the item addresses of the host's rule", %{
    tenant: tenant,
    slice: slice
  } do
    ScriptedModel.script!([
      reads("bolt-m6"),
      answering(2, [AshAsker.DataCase.key("PO7", "10"), AshAsker.DataCase.key("PO8", "10")])
    ])

    assert {0, out} = ask(tenant, slice, %{"sku" => "bolt-m6"})

    assert Jason.decode!(out) == %{
             "answer" => 2,
             "evidence" => [
               AshAsker.DataCase.address(slice, "PO7", "10"),
               AshAsker.DataCase.address(slice, "PO8", "10")
             ]
           }

    # The model was offered the host's read and nothing else, and was asked the filled question.
    [first | _] = ScriptedModel.requests()
    assert first.tools == ["line_read"]
  end

  test "the run is recorded in the host's own tables, as the asker the host named", %{
    tenant: tenant,
    slice: slice
  } do
    ScriptedModel.script!([
      reads("nut-m6"),
      answering(1, [AshAsker.DataCase.key("PO7", "20")])
    ])

    assert {0, _out} = ask(tenant, slice, %{"sku" => "nut-m6"})

    assert AshAsker.Repo.aggregate("agent_runs", :count) == 1
    assert AshAsker.Repo.aggregate("agent_steps", :count) >= 1
  end

  test "a citation of a line the reads did not return fails the record's evidence check", %{
    tenant: tenant,
    slice: slice
  } do
    # The model reads the bolts but cites the nut. The port prints what the model cited; the
    # record's own evidence check is what names it, as an address of the host's rule.
    ScriptedModel.script!([
      reads("bolt-m6"),
      answering(1, [AshAsker.DataCase.key("PO7", "20")])
    ])

    {:ok, place} = AshAsker.Host.current().place(tenant)
    {:ok, setup} = AshAsker.prepare(place, Overlay.regenerate(), slice: slice)
    {record, _run} = AshAsker.ask(setup, %{"id" => "q", "text" => "How many bolt lines?"})

    check = Enum.find(record.checks, &(&1["id"] == "evidence"))
    assert check["exit"] == 1

    assert %{"unconfirmed" => [unconfirmed]} = Jason.decode!(check["output"])
    assert unconfirmed == AshAsker.DataCase.address(slice, "PO7", "20")
  end
end
