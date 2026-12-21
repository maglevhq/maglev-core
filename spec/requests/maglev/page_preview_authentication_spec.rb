# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Maglev::PagePreviewController authentication', type: :request do
  let(:theme) { build(:theme, :predefined_pages) }

  before { Maglev::GenerateSite.call(theme: theme) }

  around do |example|
    is_authenticated = Maglev.config.is_authenticated
    Maglev.config.is_authenticated = ->(_site) { false }
    example.run
  ensure
    Maglev.config.is_authenticated = is_authenticated
  end

  it 'refuses the draft to anyone the editor refuses' do
    get '/maglev/preview'
    expect(response).to redirect_to('/nocoffee_site')
    expect(flash[:error]).to eq("You're not authorized to access the Maglev editor!")
  end

  it 'refuses a section rendered for the editor' do
    post '/maglev/preview', params: { section_id: 'any' }
    expect(response).to redirect_to('/nocoffee_site')
  end
end
