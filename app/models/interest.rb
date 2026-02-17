class Interest < ApplicationRecord
  belongs_to :food
  belongs_to :user
  
  has_many :buyer_matches, class_name: 'InterestMatch', foreign_key: 'buyer_interest_id', dependent: :destroy
  has_many :seller_matches, class_name: 'InterestMatch', foreign_key: 'seller_interest_id', dependent: :destroy
  
  enum :interest_type, { buy: 0, sell: 1 }
  
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :interest_type, presence: true
  
  scope :recent, -> { order(created_at: :desc) }
  scope :buyers, -> { where(interest_type: :buy) }
  scope :sellers, -> { where(interest_type: :sell) }

  after_create :find_matches

  def matches
    if buy?
      buyer_matches
    else
      seller_matches
    end
  end

  def active_matches
    matches.active
  end

  private

  def find_matches
    InterestMatchingJob.perform_later(self.id)
  end
end