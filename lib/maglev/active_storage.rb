# frozen_string_literal: true

require_relative 'active_storage/serving_blob'

module Maglev
  module ActiveStorage
    extend ActiveSupport::Concern

    included do
      has_one_attached :file

      after_commit :save_metadata_now, on: :create, prepend: true

      delegate :url, :download, to: :file

      validate :file_within_limits, if: -> { file.attached? }
    end

    private

    def file_within_limits
      max_byte_size = ::Maglev.config.asset_max_byte_size
      errors.add(:file, :too_big) if max_byte_size && file.byte_size > max_byte_size
      errors.add(:file, :wrong_type) unless ::Maglev.accepted_asset_type?(file.content_type)
    end

    # rubocop:disable Metrics/AbcSize
    def save_metadata_now
      file.analyze if file.attached?
      update(
        filename: file.filename.to_s,
        content_type: file.content_type,
        byte_size: file.byte_size,
        height: file.metadata['height'],
        width: file.metadata['width']
      )
    end
    # rubocop:enable Metrics/AbcSize

    module ClassMethods
      def optimized
        all.with_attached_file
      end
    end
  end
end
