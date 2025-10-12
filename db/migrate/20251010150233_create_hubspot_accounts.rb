class CreateHubspotAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :hubspot_accounts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :portal_id
      t.text :access_token
      t.text :refresh_token
      t.datetime :expires_at
      t.string :scope

      t.timestamps
    end
  end
end
