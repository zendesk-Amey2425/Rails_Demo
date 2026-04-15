require "rails_helper"

# REQUEST SPECS — test the full HTTP stack (routing → controller → model → serializer).
# Verifies the API contract the frontend depends on.
RSpec.describe "Api::V1::Tasks", type: :request do
  let(:headers) { { "Content-Type" => "application/json" } }

  describe "GET /api/v1/tasks" do
    it "returns tasks sorted newest first with correct JSON shape" do
      old_task = create(:task, text: "Old task", created_at: 2.hours.ago)
      new_task = create(:task, text: "New task", created_at: 1.minute.ago)

      get "/api/v1/tasks"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["tasks"].length).to eq(2)
      expect(json["tasks"][0]["id"]).to eq(new_task.id)
      # Verify serializer contract — frontend depends on these exact keys
      expect(json["tasks"][0].keys).to contain_exactly("id", "text", "completed", "created_at", "updated_at")
    end

    it "filters by active and completed" do
      create(:task, text: "Active")
      create(:task, :completed, text: "Done")

      get "/api/v1/tasks", params: { filter: "active" }
      expect(JSON.parse(response.body)["tasks"].length).to eq(1)

      get "/api/v1/tasks", params: { filter: "completed" }
      expect(JSON.parse(response.body)["tasks"].length).to eq(1)
    end

    it "supports limit and offset pagination" do
      create_list(:task, 5)

      get "/api/v1/tasks", params: { limit: 2, offset: 1 }

      expect(JSON.parse(response.body)["tasks"].length).to eq(2)
    end
  end

  describe "POST /api/v1/tasks" do
    it "creates a task and returns 201" do
      post "/api/v1/tasks",
           params: { task: { text: "Buy groceries" } }.to_json,
           headers: headers

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["task"]["text"]).to eq("Buy groceries")
      expect(json["task"]["completed"]).to be false
      expect(json["task"]["id"]).to be_present
    end

    it "strips whitespace from text" do
      post "/api/v1/tasks",
           params: { task: { text: "  trimmed  " } }.to_json,
           headers: headers

      expect(JSON.parse(response.body)["task"]["text"]).to eq("trimmed")
    end

    it "returns 422 for blank text with structured error" do
      post "/api/v1/tasks",
           params: { task: { text: "" } }.to_json,
           headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["error"]["code"]).to eq("validation_error")
      expect(json["error"]["details"]["text"]).to be_present
    end
  end

  describe "PATCH /api/v1/tasks/:id" do
    let!(:task) { create(:task, text: "Original") }

    it "updates the task text" do
      patch "/api/v1/tasks/#{task.id}",
            params: { task: { text: "Updated" } }.to_json,
            headers: headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["task"]["text"]).to eq("Updated")
    end

    it "toggles the completed status" do
      patch "/api/v1/tasks/#{task.id}",
            params: { task: { completed: true } }.to_json,
            headers: headers

      expect(JSON.parse(response.body)["task"]["completed"]).to be true
    end

    it "returns 404 for non-existent task" do
      patch "/api/v1/tasks/00000000-0000-0000-0000-000000000000",
            params: { task: { text: "Nope" } }.to_json,
            headers: headers

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["error"]["code"]).to eq("not_found")
    end
  end

  describe "DELETE /api/v1/tasks/:id" do
    let!(:task) { create(:task) }

    it "deletes the task and returns 204" do
      expect {
        delete "/api/v1/tasks/#{task.id}"
      }.to change(Task, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it "returns 404 for non-existent task" do
      delete "/api/v1/tasks/00000000-0000-0000-0000-000000000000"

      expect(response).to have_http_status(:not_found)
    end
  end
end
