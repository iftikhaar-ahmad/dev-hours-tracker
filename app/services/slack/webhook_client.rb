require "net/http"

module Slack
  class WebhookClient
    def initialize(webhook_url: ENV["SLACK_WEBHOOK_URL"])
      @webhook_url = webhook_url
    end

    def notify(text:, blocks: [])
      return false if webhook_url.blank?

      uri = URI.parse(webhook_url)
      response = Net::HTTP.post(
        uri,
        { text:, blocks: }.to_json,
        "Content-Type" => "application/json"
      )
      response.is_a?(Net::HTTPSuccess)
    end

    private

    attr_reader :webhook_url
  end
end
