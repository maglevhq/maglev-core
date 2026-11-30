# frozen_string_literal: true

module Maglev
  module Uikit
    module Form
      module Richtext
        class BlockButtonComponent < ViewComponent::Base
          PARAGRAPH = { name: 'paragraph', icon: 'text_paragraph' }.freeze

          # The blocks text can be made besides a paragraph
          CHOICES = [
            { name: 'heading_2', icon: 'text_heading_2' },
            { name: 'heading_3', icon: 'text_heading_3' },
            { name: 'heading_4', icon: 'text_heading_4' },
            { name: 'blockquote', icon: 'text_quote' },
            { name: 'code_block', icon: 'text_code' }
          ].freeze

          BLOCKS = CHOICES.pluck(:name).freeze

          def initialize(blocks: BLOCKS)
            @blocks = blocks
          end

          def choices
            [PARAGRAPH] + CHOICES.select { |choice| @blocks.include?(choice[:name]) }
          end
        end
      end
    end
  end
end
