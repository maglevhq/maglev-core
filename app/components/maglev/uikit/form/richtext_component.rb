# frozen_string_literal: true

module Maglev
  module Uikit
    module Form
      class RichtextComponent < ViewComponent::Base
        # What the editor can format text as, by the names of its toolbar's buttons. A setting's `formats:` offers only
        # some of them, and the editor leaves the rest out of what is pasted into it too.
        FORMATS = %w[
          bold italic underline strikethrough superscript link
          unordered_list ordered_list heading_2 heading_3 heading_4 blockquote code_block
        ].freeze

        attr_reader :label, :name, :options, :html_options

        def initialize(label:, name:, options: {}, html_options: {})
          @label = label
          @name = name
          @options = options
          @html_options = html_options || {}
        end

        def dom_id
          name.to_s.parameterize.underscore
        end

        def value
          options[:value]
        end

        def number_of_rows
          options[:rows] || 4
        end

        def line_break?
          options[:line_break] || false
        end

        # Tables hold paragraphs in their cells, so a text of line breaks has none
        def tables?
          (options[:tables] && !line_break?) || false
        end

        def formats
          options[:formats] ? FORMATS & Array(options[:formats]).map(&:to_s) : FORMATS
        end

        def edit_link_path
          options[:edit_link_path]
        end

        def placeholder
          options[:placeholder]
        end

        def label_name
          options[:label_name]
        end

        def error
          options[:error]
        end

        def build_data_action(actions)
          [html_options.dig(:data, :action), actions].compact.join(' ')
        end
      end
    end
  end
end
