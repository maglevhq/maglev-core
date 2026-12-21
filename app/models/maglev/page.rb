# frozen_string_literal: true

# == Schema Information
#
# Table name: maglev_pages
#
#  id                            :bigint           not null, primary key
#  lock_version                  :integer
#  meta_description_translations :jsonb
#  og_description_translations   :jsonb
#  og_image_url_translations     :jsonb
#  og_title_translations         :jsonb
#  og_type                       :string
#  published_at                  :datetime
#  published_payload             :jsonb
#  sections_translations         :jsonb
#  seo_title_translations        :jsonb
#  title_translations            :jsonb
#  visible                       :boolean          default(TRUE)
#  created_at                    :datetime         not null
#  updated_at                    :datetime         not null
#  layout_id                     :string
#
# Indexes
#
#  index_maglev_pages_on_layout_id  (layout_id)
#
module Maglev
  class Page < ApplicationRecord
    # The og:type a page can have, the first being what a page has when none is chosen
    OG_TYPES = %w[website article].freeze

    ## concerns ##
    include Maglev::Translatable
    include Maglev::Page::PathConcern
    include Maglev::Page::SearchConcern
    include Maglev::Page::PublishableConcern

    ## associations ##
    has_many :sections_content_stores, class_name: 'Maglev::SectionsContentStore',
                                       foreign_key: 'maglev_page_id', # required by Rails 7.0
                                       dependent: :destroy,
                                       inverse_of: :page

    ## translations ##
    translates :title, presence: true
    translates :seo_title, :meta_description
    translates :og_title, :og_description, :og_image_url
    translates :sections # LEGACY: will be removed in a future version

    ## validations ##
    validates :layout_id, presence: true
    validates :og_type, inclusion: { in: OG_TYPES }, allow_nil: true

    ## scopes ##
    scope :home, ->(locale = nil) { by_path('index', locale) }
    scope :visible, -> { where(visible: true) }
    scope :published, -> { where.not(published_at: nil) }
    scope :by_id_or_path, lambda { |id_or_path, locale = nil|
                            joins(:paths).where(id: id_or_path).or(core_by_path(id_or_path, locale))
                          }
    scope :by_path, ->(path, locale = nil) { core_by_path(path, locale).joins(:paths) }
    scope :core_by_path, lambda { |path, locale = nil|
                           where(paths: { locale: locale || Maglev::I18n.current_locale, value: path })
                         }

    ## methods ##

    def index?
      path == 'index'
    end

    def static?
      false
    end

    def og_type
      super.presence || OG_TYPES.first
    end

    def translate_in(locale, source_locale)
      %i[title seo_title meta_description og_title og_description og_image_url].each do |attr|
        translate_attr_in(attr, locale, source_locale)
      end
    end
  end
end
