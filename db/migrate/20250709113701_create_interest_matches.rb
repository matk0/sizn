class CreateInterestMatches < ActiveRecord::Migration[8.0]
  def change
    create_table :interest_matches do |t|
      t.references :buyer_interest, null: false, foreign_key: { to_table: :interests }
      t.references :seller_interest, null: false, foreign_key: { to_table: :interests }
      t.datetime :matched_at
      t.integer :status, default: 0, null: false

      t.timestamps
    end

    add_index :interest_matches, [:buyer_interest_id, :seller_interest_id], unique: true, name: 'index_interest_matches_unique_pair'
    add_index :interest_matches, :status
    add_index :interest_matches, :matched_at
  end
end
