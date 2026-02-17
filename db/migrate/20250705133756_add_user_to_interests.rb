class AddUserToInterests < ActiveRecord::Migration[8.0]
  def change
    # Remove existing interests since they don't have users associated
    Interest.delete_all
    
    add_reference :interests, :user, null: false, foreign_key: true
  end
end
