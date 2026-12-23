defmodule AshAsker.DataCase do
  @moduledoc """
  A test on the second host's database, in its own sandboxed transaction, with a fresh
  tenant and three purchase-order lines landed in it, and the address settings the
  procure-to-pay port fixes (an item is `<document>_<item>`). The settings are the
  process-wide application environment, so a test using this case is not async.
  """
  use ExUnit.CaseTemplate

  alias AshAsker.Test.{Shop, ShopHost}

  @address [
    authority: "p2p.example",
    types: %{"items" => "item"},
    parts: ["stream", "document", "item"],
    ids: %{"item" => {:join, ["document", "item"], "_"}}
  ]

  @lines [
    {"PO7", "10", "bolt-m6", 40},
    {"PO7", "20", "nut-m6", 40},
    {"PO8", "10", "bolt-m6", 15}
  ]

  setup do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(AshAsker.Repo, shared: true)
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)

    previous = Application.get_env(:ash_asker, :address)
    Application.put_env(:ash_asker, :address, @address)
    on_exit(fn -> Application.put_env(:ash_asker, :address, previous) end)

    tenant = Ash.UUID.generate()

    for {document, item, sku, quantity} <- @lines do
      Shop.load_line!(
        %{
          document: document,
          item: item,
          sku: sku,
          quantity: quantity,
          origins: [%{"source_record_id" => key(document, item)}]
        },
        actor: ShopHost.loader(tenant),
        tenant: tenant
      )
    end

    %{tenant: tenant, slice: "slice-1"}
  end

  @doc "The key a line is cited by: the pairs in the order the host's `parts` fix."
  def key(document, item), do: "stream=items;document=#{document};item=#{item}"

  @doc "The address of a line under `slice`."
  def address(slice, document, item),
    do: "https://p2p.example/#{slice}/item/#{document}_#{item}"
end
