# frozen_string_literal: true

require 'rails_helper'

describe Maglev::UnpublishPageService do
  let(:service) { described_class.new }
  let(:theme) { build(:theme) }
  let(:site) { create(:site) }
  let(:page) { create(:page) }
  let(:other_page) { create(:page, title: 'About us', path: 'about-us') }

  subject { service.call(page: page) }

  def published_stores(page = nil)
    Maglev::SectionsContentStore.published.where(maglev_page_id: page&.id).order(:handle).pluck(:handle)
  end

  context 'when the page has never been published' do
    it 'raises UnpublishedPage error' do
      expect { subject }.to raise_error(Maglev::Errors::UnpublishedPage)
    end
  end

  context 'when the page has been published' do
    before do
      Maglev::PublishService.new.call(theme: theme, site: site, page: page)
      Maglev::PublishService.new.call(theme: theme, site: site, page: other_page)
    end

    it 'removes the published copy of its own sections' do
      expect { subject }.to change { published_stores(page) }.from(['main']).to([])
    end

    it 'leaves the sections every page shares, and the other pages, published' do
      expect(published_stores).to eq(%w[_site footer header])
      expect { subject }.not_to(change { [published_stores, published_stores(other_page)] })
    end

    it 'keeps its draft, which it now needs to publish again' do
      expect { subject }.not_to(change { page.sections_content_stores.unpublished.map(&:sections_translations) })
      expect(page.reload).to have_attributes(published?: false, need_to_be_published?: true, published_payload: {})
    end

    it 'leaves the other pages published' do
      subject
      expect(other_page.reload).to be_published
    end
  end
end
