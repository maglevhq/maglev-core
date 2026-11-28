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

    # Raised by a publish service that refuses to publish, with each thing the editor must fix first
    class InvalidContent < StandardError
      # A thing to fix: the section, and the block when it's in one, that holds it, named for the editor in `label`
      Problem = Struct.new(:section_id, :block_id, :label, :message, keyword_init: true)

      attr_reader :problems

      def initialize(problems)
        @problems = problems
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
