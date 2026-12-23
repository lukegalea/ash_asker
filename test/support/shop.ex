defmodule AshAsker.Test.Shop do
  @moduledoc "The second host's model: the lines of purchase orders. Its own tables."
  use Ash.Domain, validate_config_inclusion?: false

  resources do
    resource AshAsker.Test.Shop.Line do
      define :load_line, action: :project
    end
  end
end
