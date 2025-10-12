class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.string :title
      t.text :content
      t.string :source
      t.vector :embedding, limit: 1024
      t.timestamps
    end

    add_index :documents, :embedding, using: :ivfflat, opclass: :vector_l2_ops
  end
end