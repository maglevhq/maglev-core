# frozen_string_literal: true

module Maglev
  module Editor
    module ErrorsConcern
      extend ActiveSupport::Concern

      included do
        around_action :handle_editor_errors
      end

      private

      def handle_editor_errors
        yield
      rescue Maglev::Errors::NotAuthorized
        raise # Let the main app handle this one
      rescue ActiveRecord::StaleObjectError
        handle_stale_object
      rescue Maglev::Errors::InvalidContent => e
        handle_invalid_content(e)
      rescue StandardError => e
        handle_standard_error(e)
      end

      def handle_standard_error(error)
        respond_to do |format|
          format.turbo_stream { render_turbo_stream_standard_error(error) }
          format.html { raise(error) }
        end
      end

      def handle_stale_object
        respond_to do |format|
          format.turbo_stream { render 'maglev/editor/shared/errors/stale_object_error', status: :conflict }
          format.html { redirect_to editor_root_path }
        end
      end

      def handle_invalid_content(error)
        respond_to do |format|
          format.turbo_stream do
            render 'maglev/editor/shared/errors/invalid_content', locals: { problems: error.problems },
                                                                  status: :unprocessable_content
          end
          format.html { raise(error) }
        end
      end

      def render_turbo_stream_standard_error(error)
        track_maglev_error(error)
        render 'maglev/editor/shared/errors/standard_error', status: :internal_server_error
      end

      def track_maglev_error(error)
        Rails.logger.error "[Maglev] Error: #{error.message}"
        Rails.logger.error error.backtrace.join("\n")
        Rails.error.report(error, handled: true)
      end
    end
  end
end
