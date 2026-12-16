require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module KampusEtut
  class Application < Rails::Application
    config.load_defaults 8.0
    config.autoload_lib(ignore: %w[assets tasks])

    config.time_zone = "Istanbul"
    config.i18n.default_locale = :tr
    config.i18n.available_locales = [:tr, :en]

    # Trigger, EXCLUDE kısıtı gibi PostgreSQL'e özgü yapılar schema.rb'ye yazılamadığı için SQL formatı.
    config.active_record.schema_format = :sql

    config.generators.system_tests = nil
  end
end
