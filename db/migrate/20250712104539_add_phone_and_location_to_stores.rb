class AddPhoneAndLocationToStores < ActiveRecord::Migration[8.0]
  def change
    add_column :stores, :phone, :string
    add_column :stores, :address, :string
    add_column :stores, :latitude, :decimal, precision: 10, scale: 6
    add_column :stores, :longitude, :decimal, precision: 10, scale: 6
  end
end
