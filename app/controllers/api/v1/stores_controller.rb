class Api::V1::StoresController < Api::V1::BaseController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_store, only: [:show, :update, :destroy]
  before_action :ensure_store_owner, only: [:update, :destroy]

  # GET /api/v1/stores
  def index
    @stores = Store.active.includes(:user, :store_items, :profile_picture_attachment)
    
    render json: {
      stores: @stores.map do |store|
        store_json(store)
      end
    }
  end

  # GET /api/v1/stores/:id
  def show
    @store_items = @store.store_items.available.includes(:food)
    
    render json: {
      store: store_json(@store),
      items: @store_items.map do |item|
        store_item_json(item)
      end
    }
  end

  # POST /api/v1/stores
  def create
    # Check if user already has a store
    if current_user.seller?
      render json: { 
        error: 'Už máte vytvorený e-stánok',
        existing_store: store_json(current_user.store)
      }, status: :unprocessable_entity
      return
    end

    @store = current_user.build_store(store_params)

    if @store.save
      render json: {
        store: store_json(@store),
        message: 'E-stánok bol úspešne vytvorený!'
      }, status: :created
    else
      render json: {
        errors: @store.errors.full_messages,
        field_errors: @store.errors
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/v1/stores/:id
  def update
    if @store.update(store_params)
      render json: {
        store: store_json(@store),
        message: 'E-stánok bol úspešne aktualizovaný.'
      }
    else
      render json: {
        errors: @store.errors.full_messages,
        field_errors: @store.errors
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/stores/:id
  def destroy
    @store.destroy
    render json: {
      message: 'E-stánok bol úspešne zmazaný.'
    }
  end

  # PATCH /api/v1/stores/:id/toggle_active
  def toggle_active
    @store = Store.find(params[:id])
    
    unless @store.user == current_user
      render json: { error: 'Nemáte oprávnenie upravovať tento e-stánok.' }, status: :forbidden
      return
    end

    @store.update!(is_active: !@store.is_active)
    
    message = @store.is_active? ? 'E-stánok bol aktivovaný.' : 'E-stánok bol deaktivovaný.'
    
    render json: {
      store: store_json(@store),
      message: message
    }
  end

  private

  def set_store
    @store = Store.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'E-stánok nebol nájdený.' }, status: :not_found
  end

  def ensure_store_owner
    unless @store.user == current_user
      render json: { error: 'Nemáte oprávnenie upravovať tento e-stánok.' }, status: :forbidden
    end
  end

  def store_params
    params.require(:store).permit(:name, :description, :phone, :address, :latitude, :longitude, :profile_picture)
  end

  def store_json(store)
    {
      id: store.id,
      name: store.name,
      description: store.description,
      phone: store.phone,
      address: store.address,
      latitude: store.latitude,
      longitude: store.longitude,
      is_active: store.is_active,
      created_at: store.created_at,
      updated_at: store.updated_at,
      total_items: store.total_items,
      total_available_items: store.total_available_items,
      profile_picture_url: store.profile_picture.attached? ? url_for(store.profile_picture) : nil,
      owner: {
        id: store.user.id,
        name: store.user.name,
        email: store.user.email
      }
    }
  end

  def store_item_json(item)
    {
      id: item.id,
      food_id: item.food.id,
      food_name: item.food.name,
      food_kind: item.food.kind,
      quantity: item.quantity,
      unit_price: item.unit_price,
      price_unit: item.price_unit,
      is_available: item.is_available,
      created_at: item.created_at,
      updated_at: item.updated_at
    }
  end
end