require "rails_helper"

RSpec.describe "Api::V1::Stats", type: :request do
  describe "GET /api/v1/stats" do
    it "returns zero counts when no tasks exist" do
      get "/api/v1/stats"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["total_count"]).to eq(0)
      expect(json["completion_rate"]).to eq(0)
      expect(json["recent_tasks"]).to eq([])
    end

    it "returns correct counts and completion rate with mixed tasks" do
      create_list(:task, 3)
      create_list(:task, 2, :completed)

      get "/api/v1/stats"

      json = JSON.parse(response.body)
      expect(json["total_count"]).to eq(5)
      expect(json["completed_count"]).to eq(2)
      expect(json["active_count"]).to eq(3)
      expect(json["completion_rate"]).to eq(40)
    end

    it "returns the 5 most recent tasks in newest-first order" do
      7.times { |i| create(:task, text: "Task #{i}", created_at: (7 - i).hours.ago) }

      get "/api/v1/stats"

      recent = JSON.parse(response.body)["recent_tasks"]
      expect(recent.length).to eq(5)
      expect(recent[0]["text"]).to eq("Task 6")
      expect(recent[4]["text"]).to eq("Task 2")
    end
  end
end
