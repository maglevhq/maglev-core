# frozen_string_literal: true

require 'rails_helper'

describe 'Maglev::Editor::Publication', type: :request do
  let(:theme) { build(:theme, :predefined_pages) }
  let!(:site) { Maglev::GenerateSite.call(theme: theme) }
  let!(:home_page) { Maglev::Page.home.first }

  before do
    allow(Maglev.local_themes).to receive(:first).and_return(theme)
  end

  describe 'POST /maglev/editor/:context/:page_id/publication' do
    it 'publishes the page' do
      post "/maglev/editor/en/#{home_page.id}/publication", as: :turbo_stream

      expect(response).to have_http_status(:ok)
      expect(home_page.reload.published_at).to be_present
    end

    context 'when the publish service refuses the content' do
      let(:problems) do
        [
          Maglev::Errors::InvalidContent::Problem.new(section_id: 'abc', label: 'Hero',
                                                      message: "Heading can't be blank"),
          Maglev::Errors::InvalidContent::Problem.new(section_id: 'abc', block_id: 'def', label: 'Cards, Card 2',
                                                      message: 'Link is invalid')
        ]
      end

      before do
        refusal = ->(**) { raise Maglev::Errors::InvalidContent, problems }
        allow(Maglev.config).to receive(:services).and_return(publish: refusal)
      end

      it 'lists each problem with a link to the section or block that holds it' do
        post "/maglev/editor/en/#{home_page.id}/publication", as: :turbo_stream

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.media_type).to eq('text/vnd.turbo-stream.html')
        expect(response.body).to include('Heading can&#39;t be blank', 'Cards, Card 2', 'Link is invalid')
        expect(response.body).to include(%(href="/maglev/editor/en/#{home_page.id}/sections/abc/edit"))
        expect(response.body).to include(%(href="/maglev/editor/en/#{home_page.id}/sections/abc/blocks/def/edit"))
      end

      it 'raises for an HTML request' do
        expect do
          post "/maglev/editor/en/#{home_page.id}/publication"
        end.to raise_error(Maglev::Errors::InvalidContent,
                           "Hero: Heading can't be blank; Cards, Card 2: Link is invalid")
      end
    end
  end

  describe 'DELETE /maglev/editor/:context/:page_id/publication' do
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

    context 'when the unpublish service refuses' do
      let(:problems) do
        [Maglev::Errors::InvalidContent::Problem.new(section_id: 'abc', label: 'Our team, Hero',
                                                     message: 'Links to this page', page_id: about_page.id)]
      end

      before do
        refusal = ->(**) { raise Maglev::Errors::InvalidContent.new(problems, action: :unpublish) }
        allow(Maglev.config).to receive(:services).and_return(unpublish_page: refusal)
      end

      it 'lists each problem with a link to the section on the page that holds it' do
        delete "/maglev/editor/en/#{home_page.id}/publication", as: :turbo_stream

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('This page can&#39;t be unpublished yet', 'Our team, Hero',
                                         'Links to this page')
        expect(response.body).to include(%(href="/maglev/editor/en/#{about_page.id}/sections/abc/edit"))
        expect(home_page.reload).to be_published
      end
    end
  end
end
