class Food < ApplicationRecord
  has_many :interests, dependent: :destroy
  has_many :store_items, dependent: :destroy
  has_many :stores, through: :store_items

  serialize :harvest_months, coder: JSON
  serialize :storage_months, coder: JSON

  after_initialize :set_default_arrays

  # Scope to find foods available in a given month
  # Match exact number in JSON array: [2,...], [...,2,...], [...,2], or [2]
  scope :in_season, ->(month) {
    where(
      "harvest_months LIKE ? OR harvest_months LIKE ? OR harvest_months LIKE ? OR harvest_months = ?",
      "[#{month},%",     # at start: [2,...]
      "%,#{month},%",    # in middle: [...,2,...]
      "%,#{month}]",     # at end: [...,2]
      "[#{month}]"       # single element: [2]
    )
  }

  def self.ransackable_attributes(auth_object = nil)
    [ "created_at", "harvest_months", "id", "id_value", "kind", "name", "storage_months", "updated_at" ]
  end

  private

  def set_default_arrays
    self.harvest_months ||= []
    self.storage_months ||= []
  end
end
