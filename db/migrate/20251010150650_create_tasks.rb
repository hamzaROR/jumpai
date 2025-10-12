class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :task_type
      t.string :state
      t.jsonb :payload
      t.datetime :next_run_at

      t.timestamps
    end
  end
end
