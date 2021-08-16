class AddNotificationTokenToUser < ActiveRecord::Migration[5.2]
  def change
    enable_extension 'pgcrypto'
    add_column :users, :notification_token, :string, default: -> { 'gen_random_uuid()' }
  end
end
