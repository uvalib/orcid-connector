require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module OrcidConnector
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 6.0

    # Settings in config/environments/* take precedence over those specified here.
    # Application configuration can go into files in config/initializers
    # -- all .rb files in that directory are automatically loaded after loading
    # the framework and any gems in your application.
    require "#{config.root}/app/helpers/url_helper"
    include UrlHelper
    Rails.application.routes.default_url_options[:host] = public_site_url

    # Mitigation for CVE-2026-132825 ("Ruby2Shell", GHSA-34m4-m9fh-gqp5).
    # Rack::MethodOverride calls #upcase on the `_method` form field, which
    # can carry an attacker-chosen ISO-8859-1 charset and trigger a heap
    # overflow in Ruby 2.6. This app never uses `_method` (the remove button
    # sends a real DELETE), so drop the middleware. Restore it, if needed,
    # once the app runs on Ruby 3.3.14+, 3.4.13+ or 4.0.10+.
    config.middleware.delete Rack::MethodOverride
  end
end
