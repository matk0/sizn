class AddGdprFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :gdpr_consent, :boolean, default: false, null: false
    add_column :users, :gdpr_consent_date, :datetime
    add_column :users, :marketing_consent, :boolean, default: false, null: false
    add_column :users, :data_retention_date, :datetime
    add_column :users, :anonymized_at, :datetime
    
    add_index :users, :gdpr_consent
    add_index :users, :data_retention_date
  end
end
