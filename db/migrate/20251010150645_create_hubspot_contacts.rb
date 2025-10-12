class CreateHubspotContacts < ActiveRecord::Migration[8.0]
  def change
    create_table :hubspot_contacts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :hubspot_id
      t.string :email
      t.string :first_name
      t.string :last_name
      t.jsonb :properties

      t.timestamps
    end
  end
end
