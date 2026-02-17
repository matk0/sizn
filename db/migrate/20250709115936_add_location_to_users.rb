class AddLocationToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :address, :text
    add_column :users, :latitude, :decimal, precision: 10, scale: 6
    add_column :users, :longitude, :decimal, precision: 10, scale: 6
    add_column :users, :travel_radius, :integer, default: 50, null: false, comment: "Travel radius in kilometers"
    
    add_index :users, [:latitude, :longitude]
    add_index :users, :travel_radius
  end
end
