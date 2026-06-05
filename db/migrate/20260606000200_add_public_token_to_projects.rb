class AddPublicTokenToProjects < ActiveRecord::Migration[8.1]
  def change
    add_column :projects, :public_token, :string
    add_index :projects, :public_token, unique: true
  end
end
