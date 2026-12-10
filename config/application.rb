require_relative "boot"

require "rails"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module ShrineVsActiveStorage
  class Application < Rails::Application
    config.load_defaults 8.1
  end
end
