# frozen_string_literal: true

require 'rails_helper'

describe Maglev::Content::SortSectionBlocksService do
  let(:theme) { build(:theme) }
  let(:site) { create(:site) }
  let!(:page) { create(:page, number_of_showcase_blocks: 4) }
  let(:store) { fetch_sections_store('main', page.id) }
  let(:section) { store.find_section_by_type('showcase') }
  let(:section_id) { section['id'] }
  let(:parent_id) { nil }
  let(:block_ids) do
    [
      section.dig('blocks', 3, 'id'),
      section.dig('blocks', 0, 'id'),
      section.dig('blocks', 2, 'id'),
      section.dig('blocks', 1, 'id')
    ]
  end
  let(:fetch_theme) { double('FetchTheme', call: theme) }
  let(:fetch_site) { double('FetchSite', call: site) }
  let(:service) { described_class.new(fetch_site: fetch_site, fetch_theme: fetch_theme) }
  let(:lock_version) { nil }

  before { store.prepare_sections(theme) }

  subject do
    service.call(store: store, section_id: section_id, block_ids: block_ids, parent_id: parent_id,
                 lock_version: lock_version)
  end

  it 'sorts the blocks' do
    expect { subject }.to change {
      section['blocks'].map do |block|
        block['settings'].dig(0, 'value')
      end
    }.to ['My project #4', 'My first project', 'My project #3', 'My project #2']
  end

  context 'Given an existing page section with a version' do
    let(:lock_version) { 0 }

    # rubocop:disable Rails/SkipsModelValidations
    before { store.touch }
    # rubocop:enable Rails/SkipsModelValidations

    it 'raises an exception about the stale store' do
      expect { subject }.to raise_exception(ActiveRecord::StaleObjectError)
    end
  end

  describe 'When the blocks are sorted in the tree' do
    let!(:page) { create(:page, :with_navbar) }
    let(:site_scoped_store) { create(:sections_content_store, :site_scoped, :empty) }
    let(:store) { fetch_sections_store('header') }
    let(:section) { store.find_section_by_type('navbar') }
    let(:parent_id) { 'menu-item-1' }
    let(:block_ids) do
      [
        section.dig('blocks', 3, 'id'),
        section.dig('blocks', 2, 'id')
      ]
    end

    before do
      site_scoped_store.sections = [section]
      site_scoped_store.prepare_sections(theme)
      site_scoped_store.save!
    end

    it 'sorts the blocks' do
      expect { subject }.to change {
        site_scoped_store.reload.sections.dig(0, 'blocks').map do |block|
          block['settings'].dig(0, 'value')
        end
      }.to ['Home', 'About us', 'Our office', 'Our team']
    end

    context 'Given 10 menu items with 2 sub menu items each' do
      # with only a few blocks, the bug (sort_by! not being stable) doesn't show up
      let!(:page) do
        blocks = (1..10).flat_map do |i|
          [
            { id: "menu-#{i}", type: 'menu_item', settings: [] },
            { id: "menu-#{i}-a", type: 'menu_item', parent_id: "menu-#{i}", settings: [] },
            { id: "menu-#{i}-b", type: 'menu_item', parent_id: "menu-#{i}", settings: [] }
          ]
        end
        create(:page, header_sections: [{ id: 'navbar', type: 'navbar', settings: [], blocks: blocks }])
      end
      let(:parent_id) { nil }
      let(:block_ids) { (1..10).map { |i| "menu-#{i}" }.reverse }

      it "doesn't change the order of the sub menu items" do
        subject
        blocks = site_scoped_store.reload.sections.dig(0, 'blocks')
        (1..10).each do |i|
          sub_menu_item_ids = blocks.select { |block| block['parent_id'] == "menu-#{i}" }.pluck('id')
          expect(sub_menu_item_ids).to eq(["menu-#{i}-a", "menu-#{i}-b"])
        end
      end
    end
  end
end
