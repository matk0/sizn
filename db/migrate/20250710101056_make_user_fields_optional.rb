class MakeUserFieldsOptional < ActiveRecord::Migration[8.0]
  def change
    # Make name column nullable to support simplified registration
    change_column_null :users, :name, true
  end
end
