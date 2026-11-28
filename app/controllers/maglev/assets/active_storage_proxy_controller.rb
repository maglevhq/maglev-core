# frozen_string_literal: true

module Maglev
  module Assets
    class ActiveStorageProxyController < ::ActiveStorage::Blobs::ProxyController
      include Maglev::ResourceIdConcern

      before_action :sandbox_svg

      private

      def sandbox_svg
        return unless @blob&.svg?

        response.headers['Content-Security-Policy'] = Maglev::ActiveStorage::ServingBlob::SVG_CONTENT_SECURITY_POLICY
      end

      def set_blob
        blob = Maglev::Asset.find(resource_id).file.blob
        @blob = Maglev::ActiveStorage::ServingBlob.new(blob)
      rescue ActiveRecord::RecordNotFound
        head :not_found
      end
    end
  end
end
