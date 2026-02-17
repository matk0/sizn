class InterestMatch < ApplicationRecord
  belongs_to :buyer_interest, class_name: 'Interest'
  belongs_to :seller_interest, class_name: 'Interest'

  enum :status, {
    active: 0,
    dismissed_by_buyer: 1,
    dismissed_by_seller: 2,
    completed: 3
  }

  validates :buyer_interest_id, uniqueness: { scope: :seller_interest_id }
  validate :different_interest_types
  validate :different_users
  validate :same_food

  scope :recent, -> { order(created_at: :desc) }
  scope :for_user, ->(user) { 
    joins("JOIN interests buyer_interests ON interest_matches.buyer_interest_id = buyer_interests.id")
    .joins("JOIN interests seller_interests ON interest_matches.seller_interest_id = seller_interests.id")
    .where("buyer_interests.user_id = ? OR seller_interests.user_id = ?", user.id, user.id) 
  }

  def buyer_user
    buyer_interest.user
  end

  def seller_user
    seller_interest.user
  end

  def food
    buyer_interest.food
  end

  def other_user(current_user)
    if buyer_user == current_user
      seller_user
    elsif seller_user == current_user
      buyer_user
    else
      nil
    end
  end

  def other_interest(current_user)
    if buyer_user == current_user
      seller_interest
    elsif seller_user == current_user
      buyer_interest
    else
      nil
    end
  end

  private

  def different_interest_types
    return unless buyer_interest && seller_interest

    unless buyer_interest.buy? && seller_interest.sell?
      errors.add(:base, "Buyer interest must be 'buy' type and seller interest must be 'sell' type")
    end
  end

  def different_users
    return unless buyer_interest && seller_interest

    if buyer_interest.user_id == seller_interest.user_id
      errors.add(:base, "Cannot match interests from the same user")
    end
  end

  def same_food
    return unless buyer_interest && seller_interest

    if buyer_interest.food_id != seller_interest.food_id
      errors.add(:base, "Interests must be for the same food")
    end
  end
end
