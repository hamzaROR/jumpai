class AddOauthFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :provider, :string
    add_column :users, :uid, :string
    add_column :users, :access_token, :text
    add_column :users, :refresh_token, :text
    add_column :users, :token_expires_at, :datetime
  end
end
