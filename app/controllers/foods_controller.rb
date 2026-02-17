class FoodsController < ApplicationController
  def index
    @fruits = Food.in_season(Time.now.month).where(kind: "fruit")
    @vegetables = Food.in_season(Time.now.month).where(kind: "vegetable")
  end

  def show
    @food = Food.find(params[:id])
    @food.interests.includes(:user) # Eager load users for interests
    
    # Get available store items for this food from active stores
    @store_items = @food.store_items
                        .joins(:store)
                        .where(stores: { is_active: true })
                        .where(is_available: true)
                        .includes(store: :user)
                        .order('stores.name')
  end
end
