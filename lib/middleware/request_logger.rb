module Middleware
  # Logs structured JSON for every request with method, path, status, and duration.
  # This supplements Rails' default logging with machine-parseable output suitable
  # for log aggregators (Datadog, CloudWatch, ELK, etc.).
  #
  # Inserted early in the middleware stack so it captures the full request lifecycle
  # including time spent in other middleware.
  class RequestLogger
    def initialize(app)
      @app = app
    end

    def call(env)
      start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      status, headers, response = @app.call(env)
      duration_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round(2)

      request = ActionDispatch::Request.new(env)

      # Skip health check noise — load balancers hit /up every few seconds
      unless request.path == "/up"
        Rails.logger.info({
          event: "request.completed",
          method: request.method,
          path: request.path,
          status: status,
          duration_ms: duration_ms,
          request_id: request.request_id,
          ip: request.remote_ip
        }.to_json)
      end

      [status, headers, response]
    rescue StandardError => e
      duration_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round(2)

      Rails.logger.error({
        event: "request.failed",
        method: env["REQUEST_METHOD"],
        path: env["PATH_INFO"],
        error_class: e.class.name,
        error_message: e.message,
        duration_ms: duration_ms
      }.to_json)

      raise
    end
  end
end
