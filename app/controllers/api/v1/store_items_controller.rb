class Api::V1::StoreItemsController < Api::V1::BaseController
  before_action :authenticate_user!
  before_action :set_store
  before_action :ensure_store_owner
  before_action :set_store_item, only: [:update, :destroy]

  # GET /api/v1/stores/:store_id/store_items
  def index
    @store_items = @store.store_items.includes(:food).order('foods.name')
    
    render json: {
      store: store_json(@store),
      items: @store_items.map { |item| store_item_json(item) },
      fruits: @store_items.joins(:food).where(foods: { kind: 'fruit' }).map { |item| store_item_json(item) },
      vegetables: @store_items.joins(:food).where(foods: { kind: 'vegetable' }).map { |item| store_item_json(item) }
    }
  end

  # POST /api/v1/stores/:store_id/store_items
  def create
    @store_item = @store.store_items.build(store_item_params)

    if @store_item.save
      render json: {
        item: store_item_json(@store_item),
        message: "#{@store_item.food.name} bol pridaný do ponuky."
      }, status: :created
    else
      render json: {
        errors: @store_item.errors.full_messages,
        field_errors: @store_item.errors,
        available_foods: available_foods_json
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/v1/stores/:store_id/store_items/:id
  def update
    if @store_item.update(store_item_params)
      render json: {
        item: store_item_json(@store_item),
        message: "#{@store_item.food.name} bol aktualizovaný."
      }
    else
      render json: {
        errors: @store_item.errors.full_messages,
        field_errors: @store_item.errors
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/stores/:store_id/store_items/:id
  def destroy
    food_name = @store_item.food.name
    @store_item.destroy
    
    render json: {
      message: "#{food_name} bol odstránený z ponuky."
    }
  end

  # GET /api/v1/stores/:store_id/store_items/new
  def new
    render json: {
      available_foods: available_foods_json,
      price_units: [
        { value: 'per_100g', label: 'Cena za 100g', example: '2.50€/100g' },
        { value: 'per_1kg', label: 'Cena za 1kg', example: '15.00€/kg' }
      ]
    }
  end

  private

  def set_store
    @store = Store.find(params[:store_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'E-stánok nebol nájdený.' }, status: :not_found
  end

  def set_store_item
    @store_item = @store.store_items.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Položka nebola nájdená.' }, status: :not_found
  end

  def ensure_store_owner
    unless @store.user == current_user
      render json: { error: 'Nemáte oprávnenie spravovať túto predajňu.' }, status: :forbidden
    end
  end

  def store_item_params
    params.require(:store_item).permit(:food_id, :quantity, :unit_price, :price_unit, :is_available)
  end

  def available_foods_json
    available_foods = Food.left_joins(:store_items)
                         .where.not(store_items: { store_id: @store.id })
                         .or(Food.left_joins(:store_items).where(store_items: { id: nil }))
                         .order(:name)
    
    available_foods.map do |food|
      {
        id: food.id,
        name: food.name,
        kind: food.kind,
        harvest_months: food.harvest_months,
        storage_months: food.storage_months
      }
    end
  end

  def store_json(store)
    {
      id: store.id,
      name: store.name,
      description: store.description,
      phone: store.phone,
      address: store.address,
      is_active: store.is_active,
      total_items: store.total_items,
      total_available_items: store.total_available_items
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
      price_display: price_display(item),
      is_available: item.is_available,
      created_at: item.created_at,
      updated_at: item.updated_at,
      food: {
        id: item.food.id,
        name: item.food.name,
        kind: item.food.kind,
        harvest_months: item.food.harvest_months,
        storage_months: item.food.storage_months,
        image_url: nil  # TODO: Add image support when Food model has image attachment
      }
    }
  end

  def price_display(item)
    unit_label = item.per_100g? ? "100g" : "1kg"
    "€#{item.unit_price}/#{unit_label}"
  end
end