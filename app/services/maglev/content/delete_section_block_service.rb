# frozen_string_literal: true

module Maglev
  module Content
    class DeleteSectionBlockService
      include Injectable
      include Maglev::Content::HelpersConcern
      include Maglev::Content::PublishingStateConcern

      dependency :fetch_theme
      dependency :fetch_site

      argument :store
      argument :section_id
      argument :block_id
      argument :lock_version, default: nil

      def call
        raise Maglev::Errors::UnknownSection unless section_definition
        raise Maglev::Errors::UnknownBlock unless block_definition

        ActiveRecord::Base.transaction do
          unsafe_call
        end
      end

      private

      def unsafe_call
        if site_scoped?
          delete_section_block!(site_scoped_store)
        else
          delete_section_block!(store)
        end.tap { touch_page(store) }
      end

      def delete_section_block!(source)
        source.lock_version = lock_version if lock_version.present?

        source.sections_translations_will_change!
        delete_section_block(source)
        source.save!
      end

      # In a section whose blocks are a tree, the block's children, and theirs, go with it: left in the content, they
      # would never be drawn, yet would still count against their type's limit.
      def delete_section_block(source)
        blocks = find_blocks(source)
        ids = with_descendants(blocks, [block_id])
        blocks.delete_if { |block| ids.include?(block['id']) }
      end

      def with_descendants(blocks, ids)
        children = blocks.select { |block| ids.include?(block['parent_id']) }.pluck('id') - ids
        children.empty? ? ids : with_descendants(blocks, ids + children)
      end
    end
  end
end
