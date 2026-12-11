# frozen_string_literal: true

module Maglev
  module Uikit
    module Form
      module Richtext
        class ToolbarComponent < ViewComponent::Base
          def initialize(line_break: false, tables: false, formats: Maglev::Uikit::Form::RichtextComponent::FORMATS)
            @line_break = line_break
            @tables = tables
            @formats = formats
          end

          def format?(name)
            @formats.include?(name)
          end

          # The block formats the editor offers besides a paragraph
          def blocks
            line_break? ? [] : Maglev::Uikit::Form::Richtext::BlockButtonComponent::BLOCKS & @formats
          end

          def lists?
            !line_break? && (format?('unordered_list') || format?('ordered_list'))
          end

          def line_break?
            @line_break
          end

          def tables?
            @tables
          end
        end
      end
    end
  end
end
