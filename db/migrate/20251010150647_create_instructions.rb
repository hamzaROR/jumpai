class CreateInstructions < ActiveRecord::Migration[8.0]
  def change
    create_table :instructions do |t|
      t.references :user, null: false, foreign_key: true
      t.text :instruction_text
      t.boolean :active

      t.timestamps
    end
  end
end
