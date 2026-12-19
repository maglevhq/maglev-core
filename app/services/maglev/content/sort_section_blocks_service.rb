# frozen_string_literal: true

module Maglev
  module Content
    class SortSectionBlocksService
      include Injectable
      include Maglev::Content::HelpersConcern
      include Maglev::Content::PublishingStateConcern

      dependency :fetch_theme
      dependency :fetch_site

      argument :store
      argument :section_id
      argument :block_ids
      argument :parent_id, default: nil
      argument :lock_version, default: nil

      def call
        raise Maglev::Errors::UnknownSection unless section_definition

        ActiveRecord::Base.transaction do
          unsafe_call
        end
      end

      private

      def unsafe_call
        if site_scoped?
          sort_section_blocks!(site_scoped_store)
        else
          sort_section_blocks!(store)
        end.tap { touch_page(store) }
      end

      def sort_section_blocks!(source)
        source.lock_version = lock_version if lock_version.present?

        source.sections_translations_will_change!
        sort_section_blocks(source)
        source.save!
      end

      def sort_section_blocks(source)
        blocks = find_blocks(source)
        return if blocks.nil?

        # sort_by! is not stable, the original index keeps the order of the blocks sharing the same position
        blocks.sort_by!.with_index do |block, index|
          [new_position_of(block), index]
        end
      end

      def new_position_of(block)
        return -1 if block['parent_id'] != parent_id

        block_ids.index(block['id']) || Float::INFINITY
      end
    end
  end
end
