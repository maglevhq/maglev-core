# frozen_string_literal: true

require 'rails_helper'

describe Maglev::Section::Block do
  describe 'validation' do
    subject { block.valid? }

    let(:block) { build(:section_block) }

    it { is_expected.to eq true }

    context 'name is required' do
      let(:block) { build(:section_block, name: nil) }

      it { is_expected.to eq false }
    end

    context 'type is required' do
      let(:block) { build(:section_block, type: nil) }

      it { is_expected.to eq false }
    end
  end

  describe '.build' do
    subject { described_class.build(hash, section: nil) }

    # as the theme's YAML gives it
    let(:hash) { { name: 'Menu item', type: 'menu_item', limit: 8, settings: [], children_limit: 4 }.stringify_keys }

    it 'keeps the keys it does not know as its options' do
      expect(subject.options).to eq({ children_limit: 4 }.stringify_keys)
    end
  end
end
