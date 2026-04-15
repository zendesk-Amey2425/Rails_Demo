require "rails_helper"

RSpec.describe "Api::V1::Quotes", type: :request do
  # Sample response matching ZenQuotes API format
  let(:quote_response) do
    [{ "q" => "The only way to do great work is to love what you do.", "a" => "Steve Jobs", "h" => "<blockquote>...</blockquote>" }]
  end

  before do
    # Clear cache before each test so caching behavior is deterministic
    Rails.cache.clear
  end

  describe "GET /api/v1/quotes/random" do
    context "when upstream succeeds (cache miss)" do
      before do
        stub_request(:get, "https://zenquotes.io/api/random")
          .to_return(
            status: 200,
            body: quote_response.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns the quote from upstream" do
        get "/api/v1/quotes/random"

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json[0]["q"]).to eq("The only way to do great work is to love what you do.")
        expect(json[0]["a"]).to eq("Steve Jobs")
      end

      it "caches the response for subsequent requests" do
        # First request hits upstream
        get "/api/v1/quotes/random"
        expect(response).to have_http_status(:ok)

        # Second request should be served from cache (no additional HTTP call)
        get "/api/v1/quotes/random"
        expect(response).to have_http_status(:ok)

        # WebMock should only have seen one request to the upstream
        expect(WebMock).to have_requested(:get, "https://zenquotes.io/api/random").once
      end
    end

    context "when upstream returns an error" do
      before do
        stub_request(:get, "https://zenquotes.io/api/random")
          .to_return(status: 500, body: "Internal Server Error")
      end

      it "returns 503 with a structured error" do
        get "/api/v1/quotes/random"

        expect(response).to have_http_status(:service_unavailable)
        json = JSON.parse(response.body)
        expect(json["error"]["code"]).to eq("upstream_error")
        expect(json["error"]["message"]).to include("Failed to fetch quote")
      end
    end

    context "when upstream times out" do
      before do
        stub_request(:get, "https://zenquotes.io/api/random").to_timeout
      end

      it "returns 503 with a structured error" do
        get "/api/v1/quotes/random"

        expect(response).to have_http_status(:service_unavailable)
        json = JSON.parse(response.body)
        expect(json["error"]["code"]).to eq("upstream_error")
      end
    end

    context "when upstream returns invalid JSON" do
      before do
        stub_request(:get, "https://zenquotes.io/api/random")
          .to_return(status: 200, body: "not json at all")
      end

      it "returns 503 with a structured error" do
        get "/api/v1/quotes/random"

        expect(response).to have_http_status(:service_unavailable)
      end
    end
  end
end
