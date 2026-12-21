# frozen_string_literal: true

module Maglev
  module Editor
    module LockVersionConcern
      extend ActiveSupport::Concern

      included do
        helper_method :source_lock_version
      end

      private

      def source_lock_version
        store = @section.site_scoped? ? site_scoped_sections_store : sections_store
        store.lock_version || 0
      end

      def site_scoped_sections_store
        services.fetch_sections_store.call(page: current_maglev_page, handle: Maglev::SectionsContentStore::SITE_HANDLE)
      end
    end
  end
end
