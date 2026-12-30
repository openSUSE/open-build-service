class CreateUserSshKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :user_ssh_keys do |t|
      t.references :user, null: false, foreign_key: true, type: :integer, index: false
      t.string :title, null: false
      t.text :public_key, null: false
      t.string :fingerprint, null: false
      t.datetime :last_used_at

      t.timestamps
    end

    add_index :user_ssh_keys, %i[user_id fingerprint], unique: true
  end
end
