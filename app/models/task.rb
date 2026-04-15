class Task < ApplicationRecord
  # 280 chars mirrors Twitter-length — long enough for meaningful descriptions,
  # short enough to display cleanly in the frontend's single-line task items
  MAX_TEXT_LENGTH = 280

  validates :text, presence: { message: "can't be blank" },
                   length: { maximum: MAX_TEXT_LENGTH,
                             message: "is too long (maximum is %{count} characters)" }

  validates :completed, inclusion: { in: [true, false], message: "must be true or false" }

  # Strip leading/trailing whitespace before validation so " buy milk " becomes "buy milk".
  # This runs before the presence check, so "   " correctly fails validation.
  before_validation :normalize_text

  # Default query order: newest first, matching the frontend's display expectations
  scope :newest_first, -> { order(created_at: :desc) }
  scope :active,       -> { where(completed: false) }
  scope :completed,    -> { where(completed: true) }

  # Applies filter param from the API — returns the appropriate scope.
  # Unknown filter values fall through to :all (returns everything).
  scope :by_filter, ->(filter) {
    case filter.to_s
    when "active"    then active
    when "completed" then completed
    else                  all
    end
  }

  private

  def normalize_text
    self.text = text.strip if text.present?
  end
end
