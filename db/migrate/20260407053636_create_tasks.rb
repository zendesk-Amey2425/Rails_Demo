class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks, id: :uuid do |t|
      # Using `string` (varchar 255) rather than `text` — task descriptions are short
      # (max 280 chars enforced at model level), and string allows DB-level length checks
      t.string :text, null: false

      # Defaults to false at DB level so we never have NULL completed states
      t.boolean :completed, null: false, default: false

      t.timestamps
    end

    # Tasks are always listed by newest-first — this index supports the default sort
    # and the stats "recent tasks" query without a full table scan
    add_index :tasks, :created_at, order: :desc

    # Filter queries (active/completed) benefit from an index on completed status,
    # combined with created_at for the sort order within each filter
    add_index :tasks, [:completed, :created_at], order: { created_at: :desc }
  end
end
