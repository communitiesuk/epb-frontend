require "unleash"

module Helper
  class Toggles
    class << self
      def enabled?(toggle_name, default: false)
        client.enabled? toggle_name, nil, default
      end

    private

      def client
        @client ||= Unleash::Client.new(
          url: ENV["EPB_UNLEASH_URI"],
          app_name: "toggles-#{ENV['STAGE']}",
          log_level: ENV.fetch("APP_ENV", "development") == "development" ? Logger::WARN : Logger::ERROR,
          disable_client: ENV["APP_ENV"] == "test",
          bootstrap_config: Unleash::Bootstrap::Configuration.new,
          custom_http_headers: { 'Authorization': ENV["EPB_UNLEASH_AUTH_TOKEN"] },
        )
      end
    end
  end
end
