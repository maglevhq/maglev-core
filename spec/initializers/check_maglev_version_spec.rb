# frozen_string_literal: true

require 'rails_helper'

describe 'config/initializers/check_maglev_version.rb' do
  let(:theme) { build(:theme) }

  before do
    allow(Maglev).to receive(:local_themes).and_return([theme])
    allow(Rails.env).to receive(:test?).and_return(false)
    stub_const('Rails::Server', Class.new)
  end

  def run_check
    check = nil
    allow(Rails.application.config).to receive(:after_initialize) { |&block| check = block }
    load Maglev::Engine.root.join('config/initializers/check_maglev_version.rb')
    check.call
  end

  it 'aborts when a page has no layout' do
    create(:page).update_column(:layout_id, nil) # rubocop:disable Rails/SkipsModelValidations

    expect { run_check }.to raise_error(SystemExit).and output(/maglev:upgrade_to_v4/).to_stderr
  end

  it 'lets the server boot when every page has a layout' do
    create(:page)

    expect { run_check }.not_to raise_error
  end

  it 'lets the server boot before the pages table exists' do
    allow(Maglev::Page).to receive(:table_exists?).and_return(false)
    missing = 'relation "maglev_pages" does not exist'
    allow(Maglev::Page).to receive(:first).and_raise(ActiveRecord::StatementInvalid, missing)

    expect { run_check }.not_to raise_error
  end

  it 'lets the server boot before the pages have a layout column' do
    create(:page)
    allow(Maglev::Page).to receive(:column_names).and_return(Maglev::Page.column_names - ['layout_id'])
    allow(Maglev::Page).to receive(:first).and_return(Maglev::Page.new(layout_id: nil))

    expect { run_check }.not_to raise_error
  end
end
