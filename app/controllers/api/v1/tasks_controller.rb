module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: [:update, :destroy]

      # GET /api/v1/tasks?filter=all|active|completed&limit=20&offset=0
      #
      # The frontend's Home page fetches all tasks and filters client-side today,
      # but server-side filtering + pagination prepares us for large task lists
      # without requiring a frontend rewrite.
      def index
        tasks = Task.by_filter(params[:filter]).newest_first

        # Basic offset pagination — simple to implement and sufficient for this
        # use case. Cursor-based pagination would be better at scale but adds
        # complexity the frontend doesn't need yet.
        tasks = tasks.offset(params[:offset].to_i) if params[:offset].present?
        tasks = tasks.limit(params[:limit].to_i)   if params[:limit].present?

        log_event("tasks.listed", filter: params[:filter] || "all", count: tasks.size)
        render json: { tasks: tasks.map { |t| TaskSerializer.serialize(t) } }
      end

      # POST /api/v1/tasks
      # Body: { "task": { "text": "..." } }  OR  { "text": "..." }
      def create
        task = Task.new(task_params)
        task.save!

        log_event("task.created", task_id: task.id)
        render json: { task: TaskSerializer.serialize(task) }, status: :created
      end

      # PATCH /api/v1/tasks/:id
      # Body: { "task": { "text": "...", "completed": true } }
      def update
        @task.update!(task_params)

        log_event("task.updated", task_id: @task.id, changes: @task.previous_changes.keys)
        render json: { task: TaskSerializer.serialize(@task) }
      end

      # DELETE /api/v1/tasks/:id
      def destroy
        @task.destroy!

        log_event("task.deleted", task_id: @task.id)
        head :no_content
      end

      private

      def set_task
        @task = Task.find(params[:id])
      end

      # Accept both nested ({ task: { text: } }) and flat ({ text: }) payloads.
      # The frontend currently sends flat JSON; nested is the Rails convention.
      # Supporting both avoids a hard coupling to either format.
      def task_params
        if params.key?(:task)
          params.require(:task).permit(:text, :completed)
        else
          params.permit(:text, :completed)
        end
      end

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
