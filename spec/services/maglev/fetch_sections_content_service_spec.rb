# frozen_string_literal: true

require 'rails_helper'

describe Maglev::FetchSectionsContentService do
  let(:site) { build(:site) }
  let(:theme) { build(:theme) }
  let(:get_page_fullpath) { double('GetPageFullPath', call: nil) }
  let(:fetch_collection_items) { double('FetchCollectionItems', call: nil) }
  let(:service) do
    described_class.new(
      fetch_site: double('FetchSite', call: site),
      fetch_theme: double('FetchTheme', call: theme),
      get_page_fullpath: get_page_fullpath,
      fetch_collection_items: fetch_collection_items
    )
  end

  subject { service.call(handle: handle, page: page, locale: :en) }

  context 'the store doesn\'t exist yet' do
    let(:handle) { 'unknown' }
    let(:page) { nil }

    it { is_expected.to eq([[], 0]) }
  end

  context 'we define a different handle for the store' do
    let(:theme) { build(:theme, :layout_with_custom_handle) }
    let(:handle) { 'global_header' }
    let(:page) { nil }

    before do
      create(:sections_content_store, :global_header)
      create(:sections_content_store, :header)
    end

    it 'returns the sections' do
      expect(subject).to match_array([[
                                       # rubocop:disable Style/StringHashKeys
                                       hash_including('id' => 'xyz', 'type' => 'navbar')
                                       # rubocop:enable Style/StringHashKeys
                                     ], 0])
    end
  end

  # rubocop:disable Style/StringHashKeys
  context 'the store has some sections' do
    let(:handle) { 'main' }
    let(:page) { create(:page) }

    it 'returns the sections' do
      expect(subject).to eq([[
                              {
                                'id' => 'def',
                                'type' => 'jumbotron',
                                'settings' => [
                                  { 'id' => 'title', 'value' => 'Hello world' },
                                  { 'id' => 'body', 'value' => '<p>Lorem ipsum</p>' }
                                ],
                                'blocks' => [],
                                'lock_version' => 0
                              },
                              {
                                'id' => 'ghi',
                                'type' => 'showcase',
                                'settings' => [
                                  { 'id' => 'title', 'value' => 'Our projects' }
                                ], 'blocks' => [
                                     {
                                       'type' => 'item',
                                       'settings' => [
                                         { 'id' => 'title', 'value' => 'My first project' },
                                         { 'id' => 'image', 'value' => '/assets/screenshot-01.png' }
                                       ]
                                     }
                                   ],
                                'lock_version' => 0
                              }
                            ], 0])
    end

    context 'the section have unused settings' do
      let(:page) { create(:page, :with_unused_settings) }
      it 'skips the unused settings' do
        expect(subject).to eq([[
                                {
                                  'id' => 'ghi',
                                  'type' => 'showcase',
                                  'settings' => [
                                    { 'id' => 'title', 'value' => 'Our projects' }
                                  ], 'blocks' => [
                                       {
                                         'type' => 'item',
                                         'settings' => [
                                           { 'id' => 'title', 'value' => 'My first project' },
                                           { 'id' => 'image',
                                             'value' => '/assets/screenshot-01.png' }
                                         ]
                                       }
                                     ],
                                  'lock_version' => 0
                                }
                              ], 0])
      end
    end

    context 'the sections include a link in text type setting' do
      let(:page) { create(:page, sections: nil) }
      let!(:store) { create(:sections_content_store, :page_link_in_text, page: page) }

      it 'sets the href properties' do
        expect(get_page_fullpath).to receive(:call).with(page: '42',
                                                         locale: :en).once.and_return('/preview/awesome-path')
        expect(subject[0][0]['settings'][1]['value']).to include('<a href="/preview/awesome-path"')
      end
    end

    context 'the sections include a link in link type setting' do
      let(:page) { create(:page, sections: nil) }
      let!(:store) { create(:sections_content_store, :sidebar, :page_link_in_link, page: page) }
      let(:handle) { 'sidebar' }

      it 'sets the href properties' do
        expect(get_page_fullpath).to receive(:call).with(page: '42',
                                                         locale: :en).once.and_return('/preview/awesome-path')
        expect(subject[0][0]['blocks'][0]['settings'][1]['value']['href']).to eq('/preview/awesome-path')
      end

      context 'with an anchor to a section' do
        let!(:store) do
          create(:sections_content_store, :sidebar, :page_link_in_link, page: page).tap do |store|
            store.find_section_by_type('navbar').dig('blocks', 0, 'settings', 1)['value']['section_id'] = 'hero'
            store.save!
          end
        end

        it 'appends the anchor to the path' do
          expect(get_page_fullpath).to receive(:call).and_return('/preview/awesome-path')
          expect(subject[0][0]['blocks'][0]['settings'][1]['value']['href']).to eq('/preview/awesome-path#section-hero')
        end
      end
    end

    context 'the sections include a link to a static page' do
      let(:page) { create(:page, sections: nil) }
      let(:static_page) { build(:static_page, path_translations: { 'en' => '/products/' }) }
      let(:service) do
        described_class.new(
          fetch_site: double('FetchSite', call: site),
          fetch_theme: double('FetchTheme', call: theme),
          get_page_fullpath: get_page_fullpath,
          fetch_collection_items: fetch_collection_items,
          fetch_static_pages: double('FetchStaticPages', call: [static_page])
        )
      end
      let!(:store) do
        create(:sections_content_store, :sidebar, :page_link_in_link, page: page).tap do |store|
          link = store.find_section_by_type('navbar').dig('blocks', 0, 'settings', 1)['value']
          link['link_type'] = 'static_page'
          link['link_id'] = static_page.id
          store.save!
        end
      end
      let(:handle) { 'sidebar' }

      it 'sets the href with a single leading slash' do
        expect(subject[0][0]['blocks'][0]['settings'][1]['value']['href']).to eq('/products')
      end

      context 'the static page path is an absolute url' do
        let(:static_page) { build(:static_page, path_translations: { 'en' => 'https://www.example.com/products' }) }

        it 'leaves the url untouched' do
          expect(subject[0][0]['blocks'][0]['settings'][1]['value']['href']).to eq('https://www.example.com/products')
        end
      end
    end

    context 'the sections include collection items' do
      let!(:page) { create(:page, :featured_product) }

      it 'fetches the product from the DB' do
        expect(fetch_collection_items).to receive(:call).with(collection_id: 'products', id: 42).and_return(
          instance_double('CollectionItem', label: 'New product name', source: 'Product fetched')
        )
        expect(subject[0][0]['settings'][1]['value']['label']).to eq('New product name')
        expect(subject[0][0]['settings'][1]['value']['item']).to eq('Product fetched')
      end

      context 'the setting content points to the any item' do
        let!(:page) { create(:page, :any_featured_product) }

        it 'fetches the first product' do
          expect(fetch_collection_items).to receive(:call).with(collection_id: 'products', id: 'any').and_return(
            instance_double('CollectionItem', label: 'New product name', source: 'Product fetched')
          )
          expect(subject[0][0]['settings'][1]['value']['label']).to eq('New product name')
          expect(subject[0][0]['settings'][1]['value']['item']).to eq('Product fetched')
        end
      end
    end

    context 'there is a mirrored section' do
      let(:another_sections_content) do
        JSON.parse([
          {
            id: 'fake-section-id',
            type: 'jumbotron',
            settings: [{ id: :title, value: 'Hello world 🤓' }, { id: :body, value: '<p>Lorem ipsum!</p>' }],
            blocks: []
          }
        ].to_json)
      end
      let(:another_page) do
        create(:page, title: 'another page', path: 'another-page', sections: another_sections_content)
      end

      let(:sections_content) do
        JSON.parse([
          {
            type: 'jumbotron',
            settings: [{ id: :title, value: '' }, { id: :body, value: '' }],
            blocks: [],
            mirror_of: {
              enabled: true,
              page_id: another_page.id,
              layout_group_id: 'main',
              section_id: 'fake-section-id'
            }
          }
        ].to_json)
      end
      let!(:page) { create(:page, sections: sections_content) }

      it 'returns the sections' do
        expect(subject).to eq([[
                                {
                                  'type' => 'jumbotron',
                                  'settings' => [
                                    { 'id' => 'title', 'value' => 'Hello world 🤓' },
                                    { 'id' => 'body', 'value' => '<p>Lorem ipsum!</p>' }
                                  ],
                                  'blocks' => [],
                                  'mirror_of' => {
                                    'enabled' => true,
                                    'page_id' => another_page.id,
                                    'layout_group_id' => 'main',
                                    'section_id' => 'fake-section-id'
                                  },
                                  'lock_version' => 0
                                }
                              ], 0])
      end
    end

    context 'the sections include a site scoped section' do
      let(:page) { create(:page, sections: [{ type: 'navbar', settings: [], blocks: [] }]) }
      let!(:store) { create(:sections_content_store, :header, handle: '_site') }

      it 'returns the sections' do
        expect(subject).to match([[
                                   {
                                     'id' => 'abc',
                                     'type' => 'navbar',
                                     'lock_version' => 0,
                                     'settings' => [{ 'id' => 'logo', 'value' => 'logo.png' }],
                                     'blocks' => [
                                       a_hash_including('id' => 'menu-item-0'),
                                       a_hash_including('id' => 'menu-item-1'),
                                       a_hash_including('id' => 'menu-item-1-1'),
                                       a_hash_including('id' => 'menu-item-1-2')
                                     ]
                                   }
                                 ], 0])
      end

      # A request can fetch the sections again after rendering them (a helper in the layout, for
      # instance); the services of a request share the site scoped store.
      it 'still returns the site scoped settings once the sections have been rendered' do
        sections, = subject
        Maglev::PageComponent.new(
          site: site, theme: theme, page: page, page_sections: sections,
          context: { templates_root_path: 'theme', config: nil, rendering_mode: :live }
        ).sections

        sections, = service.call(handle: handle, page: page, locale: :en)
        expect(sections.first['settings']).to eq([{ 'id' => 'logo', 'value' => 'logo.png' }])
      end
    end
  end
  # rubocop:enable Style/StringHashKeys
end
