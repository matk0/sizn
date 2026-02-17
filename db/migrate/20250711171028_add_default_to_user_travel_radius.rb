class AddDefaultToUserTravelRadius < ActiveRecord::Migration[8.0]
  def change
    change_column_default :users, :travel_radius, 20
  end
end
