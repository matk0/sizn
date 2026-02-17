class Store < ApplicationRecord
  belongs_to :user
  has_many :store_items, dependent: :destroy
  has_many :foods, through: :store_items
  
  # Active Storage for profile picture
  has_one_attached :profile_picture
  
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :description, length: { maximum: 1000 }, allow_blank: true
  validates :user_id, uniqueness: true # Each user can have only one store
  validates :phone, presence: true, length: { maximum: 20 }
  validates :address, presence: true, length: { minimum: 10, maximum: 200 }
  validates :latitude, :longitude, presence: true, numericality: true
  
  scope :active, -> { where(is_active: true) }
  scope :inactive, -> { where(is_active: false) }
  
  # Instance methods
  def active?
    is_active?
  end
  
  def total_items
    store_items.count
  end
  
  def available_items
    store_items.where(is_available: true)
  end
  
  def total_available_items
    available_items.count
  end
  
  # Location methods
  def has_location?
    latitude.present? && longitude.present?
  end

  def distance_to(other_store_or_user)
    return nil unless has_location?
    
    other_lat = other_store_or_user.respond_to?(:latitude) ? other_store_or_user.latitude : nil
    other_lng = other_store_or_user.respond_to?(:longitude) ? other_store_or_user.longitude : nil
    
    return nil unless other_lat && other_lng
    
    haversine_distance(latitude, longitude, other_lat, other_lng)
  end
  
  # GDPR compliance - extend user anonymization
  def anonymize!
    update!(
      name: "Anonymizovaná predajňa",
      description: "Anonymizovaný obsah predajne"
    )
    
    # Anonymize store items
    store_items.update_all(
      quantity: 0,
      unit_price: 0,
      is_available: false
    )
  end
  
  private
  
  # Haversine formula for calculating distance between two points on Earth
  def haversine_distance(lat1, lon1, lat2, lon2)
    rad_per_deg = Math::PI / 180  # PI / 180
    rkm = 6371                    # Earth radius in kilometers

    dlat_rad = (lat2 - lat1) * rad_per_deg  # Delta, converted to rad
    dlon_rad = (lon2 - lon1) * rad_per_deg

    lat1_rad = lat1 * rad_per_deg
    lat2_rad = lat2 * rad_per_deg

    a = Math.sin(dlat_rad / 2)**2 + Math.cos(lat1_rad) * Math.cos(lat2_rad) * Math.sin(dlon_rad / 2)**2
    c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))

    rkm * c # Delta in kilometers
  end
end
