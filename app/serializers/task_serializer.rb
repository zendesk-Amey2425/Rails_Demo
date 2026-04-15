# Plain Ruby serializer — no gem dependency needed for a single model.
# Keeps the API response shape explicit and decoupled from the ActiveRecord model,
# so adding/removing fields doesn't accidentally change the public contract.
class TaskSerializer
  def self.serialize(task)
    {
      id: task.id,
      text: task.text,
      completed: task.completed,
      created_at: task.created_at.iso8601,
      updated_at: task.updated_at.iso8601
    }
  end
end
