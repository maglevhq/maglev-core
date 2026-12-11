# frozen_string_literal: true

module Maglev
  module Uikit
    module Form
      module Richtext
        class ButtonGroupComponent < ViewComponent::Base
          renders_many :buttons, 'Maglev::Uikit::Form::Richtext::ButtonComponent'

          # A group's buttons are its block's slots, so its content is evaluated first
          def render?
            content.present? || buttons?
          end
        end
      end
    end
  end
end
