class AddInterestTypeToInterests < ActiveRecord::Migration[8.0]
  def change
    add_column :interests, :interest_type, :integer, default: 0, null: false
    add_index :interests, :interest_type
  end
end
