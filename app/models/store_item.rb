class StoreItem < ApplicationRecord
  belongs_to :store
  belongs_to :food
  
  # Enum for price units
  enum :price_unit, { per_100g: 0, per_1kg: 1 }
  
  validates :quantity, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 999999 }
  validates :unit_price, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 999999 }
  validates :price_unit, presence: true
  validates :store_id, uniqueness: { scope: :food_id, message: "už má túto potravinu v ponuke" }
  
  scope :available, -> { where(is_available: true) }
  scope :unavailable, -> { where(is_available: false) }
  scope :in_stock, -> { where('quantity > 0') }
  scope :out_of_stock, -> { where('quantity = 0') }
  
  # Instance methods
  def available?
    is_available? && quantity > 0
  end
  
  def out_of_stock?
    quantity <= 0
  end
  
  def price_per_kg
    case price_unit
    when 'per_100g'
      unit_price * 10 # Convert 100g price to 1kg price
    when 'per_1kg'
      unit_price
    else
      unit_price
    end
  end
  
  def price_per_100g
    case price_unit
    when 'per_100g'
      unit_price
    when 'per_1kg'
      unit_price / 10 # Convert 1kg price to 100g price
    else
      unit_price
    end
  end
  
  def formatted_price
    case price_unit
    when 'per_100g'
      "#{unit_price}€/100g"
    when 'per_1kg'
      "#{unit_price}€/kg"
    else
      "#{unit_price}€"
    end
  end
  
  def formatted_quantity
    "#{quantity}kg"
  end
  
  # Auto-mark as unavailable when out of stock
  before_save :check_availability
  
  private
  
  def check_availability
    self.is_available = false if quantity <= 0
  end
end
