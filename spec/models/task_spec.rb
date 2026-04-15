require "rails_helper"

# MODEL SPECS — test validations, normalization, and scopes in isolation.
# Fast (no HTTP stack), pinpoint where business logic breaks.
RSpec.describe Task, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      task = build(:task)
      expect(task).to be_valid
    end

    it "is invalid without text" do
      task = build(:task, text: "")
      expect(task).not_to be_valid
      expect(task.errors[:text]).to include("can't be blank")
    end

    # Edge case: whitespace-only looks non-empty but should fail after strip
    it "is invalid with only whitespace" do
      task = build(:task, text: "   ")
      expect(task).not_to be_valid
    end

    it "is invalid when text exceeds 280 characters" do
      task = build(:task, text: "a" * 281)
      expect(task).not_to be_valid
    end

    # Boundary: exactly at the limit should pass
    it "is valid at exactly 280 characters" do
      task = build(:task, text: "a" * 280)
      expect(task).to be_valid
    end

    it "defaults completed to false" do
      task = Task.new(text: "test")
      expect(task.completed).to be false
    end
  end

  describe "normalization" do
    it "strips leading and trailing whitespace from text" do
      task = create(:task, text: "  buy groceries  ")
      expect(task.text).to eq("buy groceries")
    end
  end

  describe "scopes" do
    before do
      @active1    = create(:task, text: "Active 1", created_at: 2.hours.ago)
      @active2    = create(:task, text: "Active 2", created_at: 1.hour.ago)
      @completed1 = create(:task, :completed, text: "Done 1", created_at: 30.minutes.ago)
    end

    it ".newest_first returns tasks ordered by created_at descending" do
      expect(Task.newest_first.to_a).to eq([@completed1, @active2, @active1])
    end

    it ".active returns only incomplete tasks" do
      expect(Task.active).to contain_exactly(@active1, @active2)
    end

    it ".completed returns only completed tasks" do
      expect(Task.completed).to contain_exactly(@completed1)
    end

    # by_filter is the main scope the controller uses — test each valid value
    it ".by_filter handles all, active, completed, and unknown values" do
      expect(Task.by_filter("all").count).to eq(3)
      expect(Task.by_filter("active")).to contain_exactly(@active1, @active2)
      expect(Task.by_filter("completed")).to contain_exactly(@completed1)
      expect(Task.by_filter("invalid").count).to eq(3) # unknown falls through to all
    end
  end
end
