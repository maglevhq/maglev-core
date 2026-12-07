# frozen_string_literal: true

require 'rails_helper'

describe 'Maglev::Editor::Home', type: :request do
  let(:theme) { build(:theme, :predefined_pages) }
  let!(:site) { Maglev::GenerateSite.call(theme: theme) }
  let!(:home_page) { Maglev::Page.home.first }

  describe 'GET /' do
    it 'returns a redirect response if page_id is not present' do
      get '/maglev/editor'
      expect(response).to redirect_to("/maglev/editor/en/#{home_page.id}")
    end

    it 'returns a success response' do
      get "/maglev/editor/en/#{home_page.id}"
      expect(response).to be_successful
    end

    context 'the developer has added a link to the sidebar' do
      before { Maglev.config.sidebar_links = [{ label: 'Coffee', icon: 'external_link', path: :nocoffee_path }] }
      after { Maglev.config.sidebar_links = [] }

      it 'links to it from the sidebar' do
        get "/maglev/editor/en/#{home_page.id}"
        expect(response.body).to include('href="/nocoffee_site"')
          .and include('title="Coffee"')
          .and include('data-turbo="false"')
      end
    end
  end
end
