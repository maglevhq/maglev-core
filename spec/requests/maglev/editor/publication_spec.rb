# frozen_string_literal: true

require 'rails_helper'

describe 'Maglev::Editor::Publication', type: :request do
  let(:theme) { build(:theme, :predefined_pages) }
  let!(:site) { Maglev::GenerateSite.call(theme: theme) }
  let!(:home_page) { Maglev::Page.home.first }

  describe 'POST /maglev/editor/:locale/:page_id/publication' do
    it 'returns a success response' do
      post "/maglev/editor/en/#{home_page.id}/publication", headers: { accept: 'text/vnd.turbo-stream.html' }
      expect(response).to be_successful
    end
  end

  describe 'DELETE /maglev/editor/:locale/:page_id/publication' do
    let(:about_page) { create(:page, title: 'Our team', path: 'our-team') }

    before { Maglev::PublishService.call(theme: theme, site: site, page: home_page) }

    it 'unpublishes the page' do
      delete "/maglev/editor/en/#{home_page.id}/publication", as: :turbo_stream

      expect(response).to have_http_status(:ok)
      expect(home_page.reload).not_to be_published
    end

    it 'offers to unpublish a published page beside publishing it' do
      get "/maglev/editor/en/#{home_page.id}/sections"

      expect(response.body).to include('Unpublish')
    end

    it "doesn't offer to unpublish a page that isn't published" do
      get "/maglev/editor/en/#{about_page.id}/sections"

      expect(response.body).not_to include('Unpublish')
    end
  end
end
