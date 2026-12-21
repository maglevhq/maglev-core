# frozen_string_literal: true

require 'rails_helper'

describe Maglev::Content::DeleteSectionBlockService do
  let(:theme) { build(:theme) }
  let(:site) { create(:site) }
  let(:page) { create(:page) }
  let(:section_id) { page.sections.dig(1, 'id') }
  let(:block_id) { page.sections.dig(1, 'blocks', 0, 'id') }
  let(:fetch_theme) { double('FetchTheme', call: theme) }
  let(:fetch_site) { double('FetchSite', call: site) }
  let(:lock_version) { nil }
  let(:service) { described_class.new(fetch_site: fetch_site, fetch_theme: fetch_theme) }

  before { page.prepare_sections(theme) }

  subject { service.call(page: page, section_id: section_id, block_id: block_id, lock_version: lock_version) }

  it 'deletes the block' do
    expect { subject }.to change(page.sections.dig(1, 'blocks'), :size).by(-1)
  end

  describe 'When the block has children in the tree' do
    let(:page) { create(:page, :with_navbar) }
    let(:section_id) { page.sections.dig(0, 'id') }
    let(:block_id) { 'menu-item-1' }

    before do
      grandchild = { id: 'menu-item-1-1-1', parent_id: 'menu-item-1-1', type: 'menu_item', settings: [] }
      site.sections = [page.sections[0]]
      site.sections.dig(0, 'blocks') << grandchild.stringify_keys
      site.save!
    end

    it 'deletes the block with its children and theirs' do
      subject
      expect(site.reload.sections.dig(0, 'blocks').map { |block| block['id'] }).to eq(%w[menu-item-0])
    end
  end

  context 'Given the page has been modified while deleting the block' do
    let(:lock_version) { 1 }

    # rubocop:disable Rails/SkipsModelValidations
    before { page.update_column(:lock_version, 2) }
    # rubocop:enable Rails/SkipsModelValidations

    it 'raises an exception about the stale page' do
      expect { subject }.to raise_exception(ActiveRecord::StaleObjectError)
    end
  end
end
