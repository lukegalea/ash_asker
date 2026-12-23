defmodule AshAsker.Test.Shop.Line do
  @moduledoc """
  One line of a purchase order, keyed the way the procure-to-pay port fixes it: an item is
  `<document>_<item>`. Its policy lets one role read it: the asker.
  """
  use Ash.Resource,
    domain: AshAsker.Test.Shop,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshAgent.Effects]

  postgres do
    table "second_host_lines"
    repo(AshAsker.Repo)
  end

  attributes do
    uuid_primary_key :id
    attribute :document, :string, allow_nil?: false, public?: true
    attribute :item, :string, allow_nil?: false, public?: true
    attribute :sku, :string, allow_nil?: false, public?: true
    attribute :quantity, :integer, allow_nil?: false, public?: true

    attribute :origins, {:array, :map}, allow_nil?: false, default: [], public?: true
  end

  actions do
    defaults [:read]

    create :project do
      primary? true
      accept [:document, :item, :sku, :quantity, :origins]
    end
  end

  policies do
    policy action_type(:read) do
      authorize_if actor_attribute_equals(:role, :asker)
    end

    policy action_type(:create) do
      authorize_if actor_attribute_equals(:role, :loader)
    end
  end

  effects do
    action :read, kind: :read, read_only?: true, open_world?: false, intent: :inspect
    action :project, kind: :edit, destructive?: false, open_world?: false, intent: :execute
  end
end
