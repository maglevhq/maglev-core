# frozen_string_literal: true

module Maglev
  module Errors
    class SiteNotFound < StandardError; end
    class NotAuthorized < StandardError; end
    class MissingLayout < StandardError; end
    class MissingLayoutGroup < StandardError; end
    class UnknownSection < StandardError; end
    class UnknownBlock < StandardError; end
    class DuplicateSectionDefinition < StandardError; end
    class NotImplemented < StandardError; end
    class UnpublishedPage < StandardError; end

    # Raised by a publish or unpublish service that refuses, with each thing the editor must fix first
    class InvalidContent < StandardError
      # A thing to fix: the section, and the block when it's in one, that holds it, named for the editor in `label`.
      # `page_id` names the page that holds the section when it isn't the page being published or unpublished.
      Problem = Struct.new(:section_id, :block_id, :label, :message, :page_id, keyword_init: true)

      attr_reader :problems, :action

      # @param action [Symbol] what was refused, :publish or :unpublish
      def initialize(problems, action: :publish)
        @problems = problems
        @action = action
        super(problems.map { |problem| "#{problem.label}: #{problem.message}" }.join('; '))
      end
    end

    class UnknownSetting < StandardError
      def initialize(section_id, block_id, setting_id)
        key = [section_id, block_id].compact.join('.')
        super("[#{key}] The #{setting_id} setting is undeclared OR its type is unknown.")
      end
    end
  end
end
