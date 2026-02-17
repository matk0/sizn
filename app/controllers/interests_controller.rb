class InterestsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_food
  before_action :set_interest, only: [:show, :destroy]
  before_action :ensure_owner, only: [:show, :destroy]

  def new
    @interest = @food.interests.build
    @interest.interest_type = params[:interest_type] || :buy
    
    # Check if this is a modal request
    if request.headers['X-Requested-With'] == 'XMLHttpRequest' || request.headers['Turbo-Frame'] || params[:modal]
      render layout: false
    end
  end

  def create
    @interest = @food.interests.build(interest_params)
    @interest.user = current_user
    
    if @interest.save
      # Always redirect to the food page with a success message
      redirect_to @food, notice: 'Váš záujem bol úspešne zaregistrovaný!'
    else
      if request.headers['X-Requested-With'] == 'XMLHttpRequest' || request.headers['Turbo-Frame'] || params[:modal]
        render :new, layout: false, status: :unprocessable_entity
      else
        render :new
      end
    end
  end

  def show
    # Check if this is a modal request
    if request.headers['X-Requested-With'] == 'XMLHttpRequest' || request.headers['Turbo-Frame'] || params[:modal]
      render layout: false
    end
  end

  def destroy
    @interest.destroy!
    
    # Always redirect to the food page with a success message
    redirect_to @food, notice: 'Váš záujem bol úspešne odstránený!'
  end

  private

  def set_food
    @food = Food.find(params[:food_id])
  end

  def set_interest
    @interest = @food.interests.find(params[:id])
  end

  def interest_params
    params.require(:interest).permit(:name, :interest_type)
  end

  def ensure_owner
    unless @interest.user == current_user
      redirect_to @food, alert: 'Nemáte oprávnenie na túto akciu.'
    end
  end
end