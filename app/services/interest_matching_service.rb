class InterestMatchingService
  def self.find_matches_for(interest)
    new(interest).find_matches
  end

  def initialize(interest)
    @interest = interest
  end

  def find_matches
    return [] unless @interest.persisted?

    opposite_interests = find_opposite_interests
    create_matches(opposite_interests)
  end

  private

  def find_opposite_interests
    opposite_type = @interest.buy? ? :sell : :buy
    
    # Get base interests matching food and type criteria
    base_interests = Interest.joins(:user)
                            .where(food_id: @interest.food_id)
                            .where(interest_type: opposite_type)
                            .where.not(user_id: @interest.user_id)
                            .where.not(id: already_matched_interest_ids)
                            .includes(:user, :food)
    
    # Filter by location if both users have location data
    if @interest.user.has_location?
      base_interests.select do |opposite_interest|
        opposite_interest.user.has_location? && 
        @interest.user.within_travel_radius_of?(opposite_interest.user)
      end
    else
      # If no location data, return all matches (fallback behavior)
      base_interests.to_a
    end
  end

  def already_matched_interest_ids
    if @interest.buy?
      InterestMatch.where(buyer_interest: @interest).pluck(:seller_interest_id)
    else
      InterestMatch.where(seller_interest: @interest).pluck(:buyer_interest_id)
    end
  end

  def create_matches(opposite_interests)
    matches = []
    
    opposite_interests.each do |opposite_interest|
      match = create_match_between(@interest, opposite_interest)
      matches << match if match
    end
    
    matches
  end

  def create_match_between(interest1, interest2)
    buyer_interest = interest1.buy? ? interest1 : interest2
    seller_interest = interest1.sell? ? interest1 : interest2

    match = InterestMatch.new(
      buyer_interest: buyer_interest,
      seller_interest: seller_interest,
      matched_at: Time.current,
      status: :active
    )

    if match.save
      distance_info = if buyer_interest.user.has_location? && seller_interest.user.has_location?
        distance = buyer_interest.user.distance_to(seller_interest.user)
        " (distance: #{distance.round(1)}km)"
      else
        " (no location data)"
      end
      
      Rails.logger.info "Created match #{match.id} between buyer #{buyer_interest.user.name} and seller #{seller_interest.user.name} for #{buyer_interest.food.name}#{distance_info}"
      match
    else
      Rails.logger.warn "Failed to create match: #{match.errors.full_messages.join(', ')}"
      nil
    end
  end
end