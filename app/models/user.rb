class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  has_many :interests, dependent: :destroy
  has_one :store, dependent: :destroy
  
  validates :name, length: { minimum: 2, maximum: 100 }, allow_blank: true
  validates :phone, length: { maximum: 20 }, allow_blank: true
  validates :travel_radius, numericality: { greater_than: 0, less_than_or_equal_to: 500 }, allow_blank: true
  validates :address, length: { minimum: 5, maximum: 500 }, allow_blank: true
  validates :latitude, :longitude, numericality: true, allow_blank: true
  
  # GDPR validations - always required
  validates :gdpr_consent, acceptance: { message: 'musí byť akceptované' }
  
  # GDPR scopes
  scope :with_expired_retention, -> { where('data_retention_date < ?', Time.current) }
  scope :not_anonymized, -> { where(anonymized_at: nil) }
  scope :inactive_accounts, -> { where('updated_at < ?', 2.years.ago) }
  
  # GDPR callbacks
  before_create :set_gdpr_consent_date
  before_create :set_data_retention_date
  before_create :set_default_travel_radius
  
  # GDPR methods
  def anonymize!
    return if anonymized_at.present?
    
    transaction do
      update!(
        email: "anonymized_user_#{id}@example.com",
        name: "Anonymizovaný používateľ",
        phone: nil,
        address: "Anonymizovaná adresa",
        latitude: nil,
        longitude: nil,
        travel_radius: 20,
        encrypted_password: "",
        reset_password_token: nil,
        reset_password_sent_at: nil,
        remember_created_at: nil,
        anonymized_at: Time.current
      )
      
      # Anonymize associated interests
      interests.update_all(name: "Anonymizovaný záujem")
      
      # Anonymize store if exists
      store&.anonymize!
    end
  end
  
  def export_personal_data
    {
      user_data: {
        id: id,
        email: email,
        name: name,
        phone: phone,
        created_at: created_at,
        updated_at: updated_at,
        gdpr_consent: gdpr_consent,
        gdpr_consent_date: gdpr_consent_date,
        marketing_consent: marketing_consent,
        address: address,
        latitude: latitude,
        longitude: longitude,
        travel_radius: travel_radius
      },
      interests: interests.map do |interest|
        {
          id: interest.id,
          name: interest.name,
          kind: interest.kind,
          created_at: interest.created_at,
          food_name: interest.food&.name
        }
      end
    }
  end
  
  def can_be_anonymized?
    anonymized_at.nil? && (
      data_retention_date&.< Time.current ||
      updated_at < 2.years.ago
    )
  end

  # Location methods
  def has_location?
    latitude.present? && longitude.present?
  end

  def distance_to(other_user)
    return nil unless has_location? && other_user.has_location?
    
    haversine_distance(latitude, longitude, other_user.latitude, other_user.longitude)
  end

  def within_travel_radius_of?(other_user)
    return false unless has_location? && other_user.has_location?
    
    distance = distance_to(other_user)
    return false unless distance
    
    distance <= travel_radius && distance <= other_user.travel_radius
  end

  # Store methods
  def seller?
    store.present?
  end

  def verified_seller?
    seller? && store.is_active?
  end

  # Class method to find users within radius
  def self.within_radius(latitude, longitude, radius_km)
    # Using bounding box for initial filtering (more efficient than haversine for large datasets)
    lat_range = radius_km / 111.0  # Rough conversion: 1 degree ≈ 111 km
    lng_range = radius_km / (111.0 * Math.cos(latitude * Math::PI / 180))
    
    where(
      latitude: (latitude - lat_range)..(latitude + lat_range),
      longitude: (longitude - lng_range)..(longitude + lng_range)
    ).select do |user|
      user.has_location? && 
      haversine_distance(latitude, longitude, user.latitude, user.longitude) <= radius_km
    end
  end
  
  private
  
  def set_gdpr_consent_date
    self.gdpr_consent_date = Time.current if gdpr_consent?
  end
  
  def set_data_retention_date
    self.data_retention_date = 2.years.from_now
  end
  
  def set_default_travel_radius
    self.travel_radius ||= 20
  end

  # Haversine formula for calculating distance between two points on Earth
  def self.haversine_distance(lat1, lon1, lat2, lon2)
    rad_per_deg = Math::PI / 180  # PI / 180
    rkm = 6371                    # Earth radius in kilometers
    rm = rkm * 1000               # Radius in meters

    dlat_rad = (lat2 - lat1) * rad_per_deg  # Delta, converted to rad
    dlon_rad = (lon2 - lon1) * rad_per_deg

    lat1_rad = lat1 * rad_per_deg
    lat2_rad = lat2 * rad_per_deg

    a = Math.sin(dlat_rad / 2)**2 + Math.cos(lat1_rad) * Math.cos(lat2_rad) * Math.sin(dlon_rad / 2)**2
    c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))

    rkm * c # Delta in kilometers
  end

  def haversine_distance(lat1, lon1, lat2, lon2)
    self.class.haversine_distance(lat1, lon1, lat2, lon2)
  end

  # Allow skipping location validation in test environment
  def skip_location_validation?
    Rails.env.test? && !instance_variable_defined?(:@require_location_validation)
  end

  def require_location_validation!
    @require_location_validation = true
  end
end
