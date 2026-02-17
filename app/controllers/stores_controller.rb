class StoresController < ApplicationController
  before_action :set_store, only: [:show, :success, :edit, :update, :toggle_active]
  before_action :authenticate_user!, except: [:show]
  before_action :ensure_owner, only: [:success, :edit, :update, :toggle_active]
  
  # Public store page - no authentication required
  def show
    @store_items = @store.store_items.available.includes(:food)
    @fruits = @store_items.joins(:food).where(foods: { kind: 'fruit' })
    @vegetables = @store_items.joins(:food).where(foods: { kind: 'vegetable' })
  end
  
  # Create new store form
  def new
    # Redirect if user already has a store
    if current_user.seller?
      redirect_to current_user.store, notice: 'Už máte vytvorený e-stánok.'
      return
    end
    
    @store = current_user.build_store
  end
  
  # Create store
  def create
    # Ensure user doesn't already have a store
    if current_user.seller?
      redirect_to current_user.store, notice: 'Už máte vytvorený e-stánok.'
      return
    end
    
    @store = current_user.build_store(store_params)
    
    if @store.save
      redirect_to success_store_path(@store), notice: 'E-stánok bol úspešne vytvorený!'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  # Store creation success page
  def success
    # @store is already set by set_store
  end
  
  # Edit store form
  def edit
  end
  
  # Update store
  def update
    if @store.update(store_params)
      redirect_to @store, notice: 'E-stánok bol úspešne aktualizovaný.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  # Toggle store active status
  def toggle_active
    @store.update!(is_active: !@store.is_active)
    
    if @store.is_active?
      redirect_to @store, notice: 'E-stánok bol aktivovaný.'
    else
      redirect_to @store, notice: 'E-stánok bol deaktivovaný.'
    end
  end
  
  private
  
  def set_store
    @store = Store.find(params[:id])
  end
  
  def ensure_owner
    unless @store.user == current_user
      redirect_to @store, alert: 'Nemáte oprávnenie upravovať tento e-stánok.'
    end
  end
  
  def store_params
    params.require(:store).permit(:name, :description, :profile_picture, :phone, :address, :latitude, :longitude)
  end
end