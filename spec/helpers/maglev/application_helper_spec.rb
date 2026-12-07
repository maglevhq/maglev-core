# frozen_string_literal: true

require 'rails_helper'

describe Maglev::ApplicationHelper do
  let(:title) { nil }
  let(:primary_color) { '#040712' }
  let(:logo) { nil }
  let(:sidebar_links) { nil }
  let(:site) { build(:site) }
  let(:config) do
    Maglev::Config.new.tap do |config|
      config.title = title
      config.primary_color = primary_color
      config.logo = logo
      config.sidebar_links = sidebar_links
    end
  end

  helper do
    def maglev_config; end
    def maglev_site; end
  end

  before do
    allow(helper).to receive(:maglev_config).and_return(config)
    allow(helper).to receive(:maglev_site).and_return(site)
  end

  describe '#maglev_editor_title' do
    subject { helper.maglev_editor_title }

    it 'returns the default title' do
      expect(subject).to eq 'Maglev - EDITOR'
    end

    context 'the developer has set a custom title (String)' do
      let(:title) { 'My awesome CMS' }

      it 'returns the new title' do
        expect(subject).to eq 'My awesome CMS'
      end
    end

    context 'the developer has set a custom title (Proc)' do
      let(:title) { ->(site) { "#{site.name}!" } }

      it 'returns the new title' do
        expect(subject).to eq 'My awesome site!'
      end
    end
  end

  describe '#maglev_primary_hex_color' do
    subject { helper.maglev_primary_hex_color }

    it 'returns the primary color in a hexadecimal format' do
      expect(subject).to eq '#040712'
    end
  end

  describe '#maglev_primary_rgb_color' do
    subject { helper.maglev_primary_rgb_color }

    it 'returns the primary color in RGB (array)' do
      expect(subject).to eq [4, 7, 18]
    end

    context 'short version of the primary color' do
      let(:primary_color) { '#345' }

      it 'returns the primary color in RGB (array)' do
        expect(subject).to eq [51, 68, 85]
      end
    end
  end

  describe '#maglev_editor_logo_url' do
    subject { helper.maglev_editor_logo_url }

    it 'returns the default logo url' do
      expect(helper).to receive(:asset_path).with('maglev/logo.svg')
      subject
    end

    context 'the developer has replaced the logo by a String' do
      let(:logo) { 'new-logo.png' }

      it 'returns the new logo' do
        expect(subject).to include '/assets/new-logo-'
      end
    end

    context 'the developer has replaced the logo by a Proc' do
      let(:logo) { ->(_site) { 'https://cdn.stuff.net/site-logo.png' } }

      it 'returns the new logo' do
        expect(subject).to eq 'https://cdn.stuff.net/site-logo.png'
      end
    end
  end

  describe '#maglev_editor_sidebar_links' do
    subject { helper.maglev_editor_sidebar_links }

    it 'returns no links by default' do
      expect(subject).to eq []
    end

    context 'the developer has added links' do
      let(:sidebar_links) do
        [
          { label: 'Website', icon: 'global', path: 'https://www.mysite.dev' },
          { label: 'Coffee', icon: 'external_link', path: :nocoffee_path, position: :bottom },
          {
            label: ->(site) { "#{site.name} settings" },
            icon: 'settings',
            path: ->(site) { "/sites/#{site.name.parameterize}" }
          }
        ]
      end

      it 'returns each link with its label, icon, path and position' do
        expect(subject).to eq [
          { label: 'Website', icon: 'global', path: 'https://www.mysite.dev', position: :top },
          { label: 'Coffee', icon: 'external_link', path: '/nocoffee_site', position: :bottom },
          { label: 'My awesome site settings', icon: 'settings', path: '/sites/my-awesome-site', position: :top }
        ]
      end
    end
  end
end
