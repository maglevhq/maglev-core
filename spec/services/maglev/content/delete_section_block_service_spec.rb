# frozen_string_literal: true

require 'rails_helper'

describe Maglev::Content::DeleteSectionBlockService do
  let(:theme) { build(:theme) }
  let(:site) { create(:site) }
  let(:page) { create(:page) }
  let(:store) { fetch_sections_store('main', page.id) }
  let(:section) { store.find_section_by_type('showcase') }
  let(:section_id) { section['id'] }
  let(:block_id) { section.dig('blocks', 0, 'id') }
  let(:fetch_theme) { double('FetchTheme', call: theme) }
  let(:fetch_site) { double('FetchSite', call: site) }
  let(:lock_version) { nil }
  let(:service) { described_class.new(fetch_site: fetch_site, fetch_theme: fetch_theme) }

  before { store.prepare_sections(theme) }

  subject { service.call(store: store, section_id: section_id, block_id: block_id, lock_version: lock_version) }

  it 'deletes the block' do
    expect { subject }.to change(section['blocks'], :size).by(-1)
  end

  describe 'When the block has children in the tree' do
    let(:site_scoped_store) { create(:sections_content_store, :site_scoped, :empty) }
    let(:store) do
      create(:page, :with_navbar)
      fetch_sections_store('header')
    end
    let(:section) { store.find_section_by_type('navbar') }
    let(:block_id) { 'about' }

    before do
      site_scoped_store.sections = [{
        id: section_id,
        type: 'navbar',
        settings: [{ id: :logo, value: 'logo.png' }],
        blocks: [
          menu_item('home'),
          menu_item('about'),
          menu_item('about-team', parent_id: 'about'),
          menu_item('contact'),
          menu_item('about-team-lead', parent_id: 'about-team'),
          menu_item('contact-email', parent_id: 'contact')
        ]
      }.deep_stringify_keys]
      site_scoped_store.prepare_sections(theme)
      site_scoped_store.save!
    end

    def menu_item(id, parent_id: nil)
      { id: id, type: 'menu_item', parent_id: parent_id, settings: [{ id: :label, value: id }] }.compact
    end

    it 'deletes the block with its children and theirs, and leaves the other blocks' do
      subject
      expect(site_scoped_store.reload.sections.dig(0, 'blocks').map { |block| block['id'] }).to eq(
        %w[home contact contact-email]
      )
    end
  end

  context 'Given the store has been modified while deleting the block' do
    let(:lock_version) { 0 }

    # rubocop:disable Rails/SkipsModelValidations
    before { store.touch }
    # rubocop:enable Rails/SkipsModelValidations

    it 'raises an exception about the stale store' do
      expect { subject }.to raise_exception(ActiveRecord::StaleObjectError)
    end
  end
end
