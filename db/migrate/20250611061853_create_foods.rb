class CreateFoods < ActiveRecord::Migration[8.0]
  def change
    create_table :foods do |t|
      t.string :name
      t.string :kind
      t.text :harvest_months, default: "[]"
      t.text :storage_months, default: "[]"

      t.timestamps
    end
  end
end
