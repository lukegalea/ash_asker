defmodule AshAsker.Test.ShopHost do
  @moduledoc """
  The second host of the asker: its own tables, its own actor (a role on a struct, no grant
  model) and the procure-to-pay id rule for an item. It shares nothing with the first host
  but the package.
  """
  @behaviour AshAsker.Host

  alias AshAsker.Test.Clerk

  @impl true
  def otp_app, do: :ash_asker

  @impl true
  def ontology_source, do: AshAsker.Test.ShopSource

  @impl true
  def landing_kind, do: "landing"

  @impl true
  def place(tenant), do: {:ok, %{organization_id: tenant}}

  @impl true
  def provision_asker(_tenant), do: :ok

  @impl true
  def asker(%{organization_id: tenant}),
    do: %Clerk{id: "asker", role: :asker, organization_id: tenant}

  @impl true
  def actor_for("asker", tenant),
    do: {:ok, %Clerk{id: "asker", role: :asker, organization_id: tenant}}

  def actor_for(_id, _tenant), do: {:error, :not_a_clerk}

  @impl true
  def principal_of(%Clerk{id: "asker"}), do: {:ok, "asker"}
  def principal_of(_actor), do: :error

  @doc "The actor that writes the sample lines."
  def loader(tenant), do: %Clerk{id: "loader", role: :loader, organization_id: tenant}
end
