# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Maglev::Page, type: :model do
  it 'has a valid factory' do
    expect(build(:page)).to be_valid
  end

  describe 'JSON translation fields initialization' do
    it 'initializes translation fields with empty hashes when nil' do
      # Create a page without setting translation fields (simulating MySQL behavior)
      page = described_class.new(title_translations: nil)
      expect(page.title).to eq nil
    end

    it 'preserves existing translation values when not nil' do
      existing_translations = { en: 'Test Title' }
      page = described_class.new(title_translations: existing_translations)

      expect(page.title_translations).to eq(existing_translations.stringify_keys)
    end
  end

  describe '#index?' do
    subject { page.index? }

    let(:page) { build(:page) }

    it { is_expected.to eq true }

    context 'the path is different from index' do
      let(:page) { build(:page, path: '404') }

      it { is_expected.to eq false }
    end
  end

  describe '#og_type' do
    it 'is website when none is chosen' do
      expect(build(:page).og_type).to eq 'website'
    end

    it 'is the one chosen' do
      expect(build(:page, og_type: 'article').og_type).to eq 'article'
    end

    it 'refuses a type other than website or article' do
      page = build(:page, og_type: 'video')
      expect(page).not_to be_valid
      expect(page.errors[:og_type]).to be_present
    end

    it 'is website for a published page whose payload has none' do
      page = build(:page, :published, og_type: 'article', published_payload: { layout_id: 'default' })
      page.apply_published_payload
      expect(page.og_type).to eq 'website'
    end
  end

  describe '#published?' do
    let(:page) { build(:page) }

    subject { page.published? }

    it { is_expected.to eq false }

    context 'the page has been published' do
      let(:page) { build(:page, published_at: Time.current) }

      it { is_expected.to eq true }
    end
  end

  describe '#need_to_be_published?' do
    let(:page) { build(:page) }

    subject { page.need_to_be_published? }

    context 'the page has never been published' do
      let(:page) { build(:page) }

      it { is_expected.to eq true }
    end

    context 'the page has been published' do
      let(:page) { build(:page, :published) }

      it { is_expected.to eq false }

      context 'the page has just been modified and not published yet' do
        before do
          page.save
          page.update(title: 'New title')
        end

        it { is_expected.to eq true }
      end
    end
  end

  describe 'scopes' do
    describe '.by_id_or_path' do
      let!(:page) { create(:page) }

      it 'returns the page from its id' do
        expect(described_class.by_id_or_path(page.id).count).to eq 1
      end

      it 'returns the page from its path' do
        expect(described_class.by_id_or_path('index').count).to eq 1
      end
    end

    describe '.published' do
      let!(:published_page) { create(:page, :published) }

      before { create(:page, title: 'About us', path: 'about-us') }

      it 'returns only the pages that have been published' do
        expect(described_class.published).to contain_exactly(published_page)
      end
    end
  end
end

# == Schema Information
#
# Table name: maglev_pages
#
#  id                            :bigint           not null, primary key
#  lock_version                  :integer
#  meta_description_translations :jsonb
#  og_description_translations   :jsonb
#  og_image_url_translations     :jsonb
#  og_title_translations         :jsonb
#  og_type                       :string
#  published_at                  :datetime
#  published_payload             :jsonb
#  sections_translations         :jsonb
#  seo_title_translations        :jsonb
#  title_translations            :jsonb
#  visible                       :boolean          default(TRUE)
#  created_at                    :datetime         not null
#  updated_at                    :datetime         not null
#  layout_id                     :string
#
# Indexes
#
#  index_maglev_pages_on_layout_id  (layout_id)
#
