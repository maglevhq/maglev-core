# frozen_string_literal: true

require 'rails_helper'

describe Maglev::PageComponent do
  let(:theme) { build(:theme) }
  let(:site) { build(:site) }
  let(:page) { build(:page) }
  # rubocop:disable Style/StringHashKeys
  let(:page_sections) do
    [
      {
        'id' => 'jumbotron-0',
        'type' => 'jumbotron',
        'settings' => [{ 'id' => 'title', 'value' => 'Hello world' }],
        'blocks' => []
      }
    ]
  end
  # rubocop:enable Style/StringHashKeys
  let(:component) do
    described_class.new(
      site: site,
      theme: theme,
      page: page,
      page_sections: page_sections,
      context: { templates_root_path: 'theme', config: nil, rendering_mode: :live }
    )
  end

  describe '#sections' do
    it "doesn't change the section hashes it was given" do
      original = page_sections.deep_dup

      component.sections

      expect(page_sections).to eq(original)
    end

    it 'gives its section components symbol keys' do
      expect(component.sections.first.attributes).to include(id: 'jumbotron-0', type: 'jumbotron')
    end
  end
end
