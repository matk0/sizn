class DashboardController < ApplicationController
  before_action :authenticate_user!
  
  def index
    @buy_interests = current_user.interests.where(interest_type: 'buy')
                                          .includes(:food)
                                          .order(created_at: :desc)
    
    @sell_interests = current_user.interests.where(interest_type: 'sell')
                                           .includes(:food)
                                           .order(created_at: :desc)
    
    @interest_matches = InterestMatch.joins(
                                     "JOIN interests buyer_interests ON interest_matches.buyer_interest_id = buyer_interests.id " +
                                     "JOIN interests seller_interests ON interest_matches.seller_interest_id = seller_interests.id"
                                   )
                                   .where(
                                     "(buyer_interests.user_id = ? OR seller_interests.user_id = ?) AND interest_matches.status = ?",
                                     current_user.id, current_user.id, InterestMatch.statuses[:active]
                                   )
                                   .includes(
                                     buyer_interest: [:user, :food],
                                     seller_interest: [:user, :food]
                                   )
                                   .order(created_at: :desc)
    
    @interests_summary = {
      total_count: current_user.interests.count,
      buy_count: @buy_interests.count,
      sell_count: @sell_interests.count,
      matches_count: @interest_matches.count
    }
    
    # Store information for sellers
    @store = current_user.store
    if @store
      @store_summary = {
        total_items: @store.total_items,
        available_items: @store.total_available_items,
        fruits_count: @store.store_items.joins(:food).where(foods: { kind: 'fruit' }).count,
        vegetables_count: @store.store_items.joins(:food).where(foods: { kind: 'vegetable' }).count
      }
      @recent_store_items = @store.store_items.includes(:food).order(created_at: :desc).limit(5)
    end
  end
end