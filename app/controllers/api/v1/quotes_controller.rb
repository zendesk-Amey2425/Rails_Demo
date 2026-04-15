module Api
  module V1
    class QuotesController < ApplicationController
      # GET /api/v1/quotes/random
      #
      # Proxies to ZenQuotes API and caches the result for 10 minutes.
      # This shields the frontend from CORS issues and reduces load on the
      # upstream API (ZenQuotes rate-limits aggressive callers).
      # GET /api/v1/quotes/random?force=true
      # The force param tells QuoteFetcher to skip cache and fetch a new quote.
      # Sent by the frontend only when the user clicks the refresh button.
      def random
        force = ActiveModel::Type::Boolean.new.cast(params[:force]) || false
        result = QuoteFetcher.call(force: force)

        if result[:success]
          log_event("quotes.served", cached: result[:cached])
          render json: result[:data]
        else
          log_event("quotes.fetch_failed", reason: result[:error])
          render json: error_payload(
            "upstream_error",
            "Failed to fetch quote from upstream service"
          ), status: :service_unavailable
        end
      end

      private

      def log_event(event, data = {})
        Rails.logger.info({
          event: event,
          request_id: request.request_id,
          **data
        }.to_json)
      end
    end
  end
end
