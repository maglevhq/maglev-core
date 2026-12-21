# frozen_string_literal: true

Maglev.configure do |config|
  # Title of the Editor window
  # config.title = 'Maglev - Editor'
  # config.title = ->(site) { "#{site.name} 👋" }

  # Logo of the Editor (top left corner).
  # Put your custom logo in the app/assets/images folder of your Rails application.
  # config.logo = 'logo.png'
  # Or use the following option:
  # config.logo = ->(site) { site.siteable.avatar_url }
  # config.logo = ->(site) { ActionController::Base.helpers.asset_path('logo.png') }

  # Favicon (window tab)
  # Put your custom favicon in the app/assets/images folder of your Rails application.
  # config.favicon = 'favicon.ico'
  # Or use the following options:
  # config.favicon = ->(site) { site.siteable.favicon_url }
  # config.favicon = ->(site) { ActionController::Base.helpers.asset_path('favicon.png') }

  # Primary color of the Editor
  # config.primary_color = '#040712'

  # Action triggered when clicking on the very bottom left button in the Editor
  # NOTE: If you want the user to signed out from the Editor UI once the back action has been triggered,
  # you'll have to clear the `maglev_site_id` session variable.
  # config.back_action = 'https://www.mysite.dev' # External url
  # config.back_action = :my_account_path # name of the route in your Rails application
  # config.back_action = ->(site) { redirect_to main_app.my_account_path(site_id: site.id) }

  # Extra links in the Editor's sidebar, to pages of your application. Each needs a label (a String or a Proc), the
  # name of one of the Editor's icons and a path: a url, the name of a route in your Rails application or a Proc. A
  # link with `position: :bottom` sits above the link leaving the Editor rather than below the Editor's own links.
  # config.sidebar_links = [
  #   { label: 'Products', icon: 'archive_stack', path: :products_path },
  #   { label: 'Settings', icon: 'settings', path: ->(site) { main_app.settings_path(site_id: site.id) },
  #     position: :bottom }
  # ]

  # I18n locale used in the Editor UI (by default, I18n.locale will be used)
  # config.ui_locale = 'fr' # make sure your locale has been registered in Rails.
  # config.ui_locale = :find_my_locale # name of any protected method from your Rails application controller
  # config.ui_locale = ->(site) { 'fr' }

  # Default locales of a site. By default, Maglev will use English (en).
  # This setting will only be used when creating the site.
  # If you want add more locales to your site, check out the docs: https://docs.maglev.dev/guides/setup-multiple-languages.
  # The first locale of the array will be considered as the default locale of the site
  # config.default_site_locales = [
  #  { label: 'English', prefix: 'en' },
  #  { label: 'French', prefix: 'fr' }
  # ]

  # Editor UI authentication (https://docs.maglev.dev/guides/setup-authentication)
  # config.is_authenticated = :editor_allowed? # name of any protected method from your Rails application controller
  # config.is_authenticated = ->(site) { current_user&.role == 'editor' }

  # Base class for Maglev::ApplicationController (inherit auth, layout, etc. from your app).
  # Set this in an initializer that runs before Maglev controllers are loaded
  # if you use something other than ApplicationController.
  # config.parent_controller = 'ApplicationController'

  # Uploader engine (:active_storage is the default one)
  # Checkout https://github.com/MarsBased/maglevcms-shrine for an example of a custom uploader
  # config.uploader = 'Maglev::Shrine::Uploader'
  config.uploader = :active_storage

  # Collections mapping (https://docs.maglev.dev/guides/setup-collections)
  # config.collections = {
  #   products: {
  #     model: 'Product',
  #     fields: {
  #       label: :name,
  #       image: :thumbnail_url
  #     }
  #   }
  # }

  # Pagination configuration
  # config.pagination = {
  #   pages: -1 # -1 means no pagination
  #   assets: 16 # number of assets displayed per page in the assets modal
  # }

  # Let your content editors references existing pages of your application but
  # not served/rendered by Maglev.
  # config.static_pages = [
  #   {
  #     title: { en: 'Products', fr: 'Produits' },
  #     path: { en: 'products', fr: 'fr/produits' }
  #   },
  #   {
  #     title: { en: 'Authentication', fr: 'Authentification' },
  #     path: { en: 'sign-in', fr: 'fr/se-connecter' }
  #   }
  # ]

  # Prevent the content editors to create pages sharing the same path with other
  # existing pages of the application.
  # config.reserved_paths = %w(products sign-in search posts/*)

  # Extra Tailwind CSS folders to watch for changes.
  # To be used if you need to implement a custom component in a folder of the main app.
  # config.tailwindcss_folders = []
end
