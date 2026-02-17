class CreateStoreItems < ActiveRecord::Migration[8.0]
  def change
    create_table :store_items do |t|
      t.references :store, null: false, foreign_key: true
      t.references :food, null: false, foreign_key: true
      t.decimal :quantity, precision: 10, scale: 2, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.integer :price_unit, null: false # enum: per_100g=0, per_1kg=1
      t.boolean :is_available, default: true

      t.timestamps
    end
    
    add_index :store_items, [:store_id, :food_id], unique: true # Each store can have only one item per food
  end
end
