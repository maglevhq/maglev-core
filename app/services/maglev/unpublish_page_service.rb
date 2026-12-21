# frozen_string_literal: true

module Maglev
  # Take a published page off the site: its address answers 404 again, as it did before it was first published.
  # The page keeps its draft, so it can be published again. The sections it shares with other pages (site scoped
  # sections, a layout's groups which aren't page scoped) stay published, since the other pages still show them.
  class UnpublishPageService
    include Injectable

    # The editor calls the container's unpublish_page with the theme and site too, as it does publish, for a host app's
    # own service to use
    argument :page

    def call
      raise Maglev::Errors::UnpublishedPage unless page.published?

      ActiveRecord::Base.transaction do
        page.sections_content_stores.published.destroy_all
        page.update!(published_at: nil, published_payload: {})
      end
      true
    end
  end
end
