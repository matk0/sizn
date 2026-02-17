class StoreItemsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_store
  before_action :ensure_store_owner
  before_action :set_store_item, only: [:show, :edit, :update, :destroy]
  
  # List all store items for management
  def index
    @store_items = @store.store_items.includes(:food).order('foods.name')
    @fruits = @store_items.joins(:food).where(foods: { kind: 'fruit' })
    @vegetables = @store_items.joins(:food).where(foods: { kind: 'vegetable' })
  end
  
  # Show individual store item (for management)
  def show
  end
  
  # Create new store item form
  def new
    @store_item = @store.store_items.build
    @available_foods = Food.left_joins(:store_items)
                          .where.not(store_items: { store_id: @store.id })
                          .or(Food.left_joins(:store_items).where(store_items: { id: nil }))
                          .order(:name)
  end
  
  # Create store item
  def create
    @store_item = @store.store_items.build(store_item_params)
    
    if @store_item.save
      redirect_to store_store_items_path(@store), notice: "#{@store_item.food.name} bol pridaný do ponuky."
    else
      @available_foods = Food.left_joins(:store_items)
                            .where.not(store_items: { store_id: @store.id })
                            .or(Food.left_joins(:store_items).where(store_items: { id: nil }))
                            .order(:name)
      render :new, status: :unprocessable_entity
    end
  end
  
  # Edit store item form
  def edit
  end
  
  # Update store item
  def update
    if @store_item.update(store_item_params)
      redirect_to store_store_items_path(@store), notice: "#{@store_item.food.name} bol aktualizovaný."
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  # Delete store item
  def destroy
    food_name = @store_item.food.name
    @store_item.destroy
    redirect_to store_store_items_path(@store), notice: "#{food_name} bol odstránený z ponuky."
  end
  
  private
  
  def set_store
    @store = Store.find(params[:store_id])
  end
  
  def set_store_item
    @store_item = @store.store_items.find(params[:id])
  end
  
  def ensure_store_owner
    unless @store.user == current_user
      redirect_to @store, alert: 'Nemáte oprávnenie spravovať túto predajňu.'
    end
  end
  
  def store_item_params
    params.require(:store_item).permit(:food_id, :quantity, :unit_price, :price_unit, :is_available)
  end
end