module Api
  module V1
    class StatsController < ApplicationController
      # GET /api/v1/stats
      #
      # Returns aggregate counts and the 5 most recent tasks.
      # Uses SQL COUNT to avoid loading all records into memory —
      # important once the task list grows beyond trivial size.
      def show
        total     = Task.count
        completed = Task.completed.count
        active    = total - completed

        # Integer percentage, rounded — matches the frontend's Math.round() behavior
        completion_rate = total > 0 ? ((completed.to_f / total) * 100).round : 0

        recent_tasks = Task.newest_first.limit(5)

        log_event("stats.viewed", total: total)

        render json: {
          total_count: total,
          completed_count: completed,
          active_count: active,
          completion_rate: completion_rate,
          recent_tasks: recent_tasks.map { |t| TaskSerializer.serialize(t) }
        }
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
