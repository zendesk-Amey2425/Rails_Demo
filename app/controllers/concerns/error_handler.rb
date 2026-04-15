# Provides consistent JSON error responses across all API endpoints.
# Every error body follows the shape: { error: { code:, message:, details: } }
# so the frontend can parse errors uniformly regardless of the failure type.
module ErrorHandler
  extend ActiveSupport::Concern

  included do
    # rescue_from matches in REVERSE declaration order (last declared = first checked).
    # StandardError must be declared FIRST so specific handlers take priority over it.
    rescue_from StandardError, with: :handle_internal_error
    rescue_from ActionController::ParameterMissing, with: :handle_bad_request
    rescue_from ActiveRecord::RecordInvalid,  with: :handle_validation_error
    rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  end

  private

  def handle_not_found(exception)
    log_error("record_not_found", exception)
    render json: error_payload("not_found", "Resource not found"), status: :not_found
  end

  def handle_validation_error(exception)
    log_error("validation_error", exception)
    render json: error_payload(
      "validation_error",
      "Validation failed",
      exception.record.errors.messages
    ), status: :unprocessable_entity
  end

  def handle_bad_request(exception)
    log_error("bad_request", exception)
    render json: error_payload("bad_request", exception.message), status: :bad_request
  end

  def handle_internal_error(exception)
    # Log full details server-side but never expose internals to the client
    log_error("internal_error", exception, level: :error)
    render json: error_payload(
      "internal_error",
      "An unexpected error occurred"
    ), status: :internal_server_error
  end

  def error_payload(code, message, details = {})
    { error: { code: code, message: message, details: details } }
  end

  def log_error(code, exception, level: :warn)
    Rails.logger.public_send(level, {
      event: "error",
      error_code: code,
      error_class: exception.class.name,
      error_message: exception.message,
      request_id: request.request_id
    }.to_json)
  end
end
