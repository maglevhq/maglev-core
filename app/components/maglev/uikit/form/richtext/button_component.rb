# frozen_string_literal: true

module Maglev
  module Uikit
    module Form
      module Richtext
        class ButtonComponent < ViewComponent::Base
          attr_reader :name, :action_name, :icon, :label

          # table_only: the button acts on the table the cursor is in, so it is hidden outside one
          def initialize(name:, icon:, action_name: nil, label: nil, table_only: false)
            @name = name
            @action_name = action_name.presence || "toggle#{name.camelize}"
            @icon = icon
            @label = label
            @table_only = table_only
          end

          def table_only?
            @table_only
          end
        end
      end
    end
  end
end
