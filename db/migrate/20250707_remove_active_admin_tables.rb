class RemoveActiveAdminTables < ActiveRecord::Migration[8.0]
  def up
    drop_table :active_admin_comments if table_exists?(:active_admin_comments)
    drop_table :admin_users if table_exists?(:admin_users)
  end

  def down
    # This migration cannot be reversed as we're completely removing Active Admin
    raise ActiveRecord::IrreversibleMigration
  end
end