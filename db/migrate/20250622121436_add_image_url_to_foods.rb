class AddImageUrlToFoods < ActiveRecord::Migration[8.0]
  def change
    add_column :foods, :image, :string
  end
end
