class RegisterInterestsController < ApplicationController
  before_action :set_food
  before_action :redirect_if_signed_in

  def new
    @user = User.new
    @interest = Interest.new
    @interest.interest_type = params[:interest_type] || :buy
    
    # Check if this is a modal request
    if request.headers['Turbo-Frame'] || params[:modal]
      render layout: false
    end
  end

  def create
    @user = User.new(user_params)
    @interest = Interest.new(interest_params)
    
    # Use a database transaction to ensure both are created or both fail
    ActiveRecord::Base.transaction do
      if @user.save
        @interest.user = @user
        @interest.food = @food
        
        if @interest.save
          # Sign in the newly created user
          sign_in @user
          
          # Redirect to dashboard after successful registration and interest creation
          redirect_to dashboard_path, notice: 'Úspešne ste sa zaregistrovali a prejavili záujem!'
          return
        else
          # If interest creation fails, rollback the user creation
          raise ActiveRecord::Rollback
        end
      end
    end
    
    # If we get here, validation failed
    if request.headers['Turbo-Frame'] || params[:modal]
      render :new, layout: false, status: :unprocessable_entity
    else
      render :new
    end
  end

  private

  def set_food
    @food = Food.find(params[:food_id])
  end

  def redirect_if_signed_in
    if user_signed_in?
      redirect_to new_food_interest_path(@food, interest_type: params[:interest_type] || :buy), notice: 'Už ste prihlásený.'
    end
  end

  def user_params
    {
      email: params[:user_email],
      password: params[:user_password],
      password_confirmation: params[:user_password_confirmation],
      gdpr_consent: params[:user_gdpr_consent]
    }
  end

  def interest_params
    {
      name: params[:interest_name],
      interest_type: params[:interest_type] || :buy
    }
  end
end