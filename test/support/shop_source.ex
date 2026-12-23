defmodule AshAsker.Test.ShopSource do
  @moduledoc "What the second host's overlay is generated from. It has no landing type."
  @behaviour AshOntology.Source

  @impl true
  def otp_app, do: :ash_asker

  @impl true
  def resources, do: [AshAsker.Test.Shop.Line]

  @impl true
  def manifest, do: AshAgentTools.semantic_manifest(:ash_asker)

  @impl true
  def backing(_resource), do: nil

  @impl true
  def packs_dir, do: nil

  @impl true
  def sections, do: %{}
end
