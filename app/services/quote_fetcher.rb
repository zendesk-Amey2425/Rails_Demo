# Fetches a random motivational quote from ZenQuotes API with caching.
#
# Uses Rails.cache (memory store in dev, Redis/SolidCache in prod) to avoid
# hitting the upstream on every request. The 10-minute TTL balances freshness
# with rate-limit safety — ZenQuotes throttles aggressive callers.
#
# Returns a hash: { success: true/false, data: [...], cached: true/false, error: "..." }
class QuoteFetcher
  CACHE_KEY = "quotes:random"
  CACHE_TTL = 10.minutes
  UPSTREAM_URL = ENV.fetch("QUOTES_API_URL", "https://zenquotes.io/api/random")
  HTTP_TIMEOUT = 5 # seconds — fail fast rather than blocking a request thread

  # @param force [Boolean] when true, skip cache and fetch a fresh quote.
  #   Used when the user explicitly clicks the refresh button.
  #   Normal page loads still benefit from caching.
  def self.call(force: false)
    new(force: force).call
  end

  def initialize(force: false)
    @force = force
  end

  def call
    # Only check cache if this is NOT a forced refresh
    unless @force
      cached_data = Rails.cache.read(CACHE_KEY)

      if cached_data
        Rails.logger.info({ event: "quotes.cache_hit", cache_key: CACHE_KEY }.to_json)
        return { success: true, data: cached_data, cached: true }
      end
    end

    Rails.logger.info({ event: "quotes.cache_bypass", reason: @force ? "force_refresh" : "cache_miss" }.to_json)
    fetch_from_upstream
  end

  private

  def fetch_from_upstream
    uri = URI.parse(UPSTREAM_URL)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == "https")
    http.open_timeout = HTTP_TIMEOUT
    http.read_timeout = HTTP_TIMEOUT

    request = Net::HTTP::Get.new(uri.request_uri)
    request["Accept"] = "application/json"
    request["User-Agent"] = "TaskManagerBackend/1.0"

    response = http.request(request)

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.warn({
        event: "quotes.upstream_http_error",
        status: response.code,
        url: UPSTREAM_URL
      }.to_json)
      return { success: false, error: "Upstream returned #{response.code}" }
    end

    data = JSON.parse(response.body)
    Rails.cache.write(CACHE_KEY, data, expires_in: CACHE_TTL)

    Rails.logger.info({ event: "quotes.cache_miss", cache_key: CACHE_KEY }.to_json)
    { success: true, data: data, cached: false }
  rescue Net::OpenTimeout, Net::ReadTimeout => e
    Rails.logger.error({ event: "quotes.timeout", error: e.message, url: UPSTREAM_URL }.to_json)
    { success: false, error: "Upstream request timed out" }
  rescue JSON::ParserError => e
    Rails.logger.error({ event: "quotes.parse_error", error: e.message }.to_json)
    { success: false, error: "Invalid JSON from upstream" }
  rescue StandardError => e
    Rails.logger.error({ event: "quotes.unexpected_error", error_class: e.class.name, error: e.message }.to_json)
    { success: false, error: "Unexpected error fetching quote" }
  end
end
