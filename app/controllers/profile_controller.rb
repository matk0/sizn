class ProfileController < ApplicationController
  before_action :authenticate_user!
  
  def show
    @user = current_user
    @interest_summary = {
      total_interests: @user.interests.count,
      buy_interests: @user.interests.buyers.count,
      sell_interests: @user.interests.sellers.count,
      active_matches: InterestMatch.joins(
                                   "JOIN interests buyer_interests ON interest_matches.buyer_interest_id = buyer_interests.id " +
                                   "JOIN interests seller_interests ON interest_matches.seller_interest_id = seller_interests.id"
                                 )
                                 .where(
                                   "(buyer_interests.user_id = ? OR seller_interests.user_id = ?) AND interest_matches.status = ?",
                                   @user.id, @user.id, InterestMatch.statuses[:active]
                                 ).count
    }
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    
    # Debug logging
    Rails.logger.info "Profile update params: #{user_params.inspect}"
    Rails.logger.info "Address param: '#{user_params[:address]}'"
    Rails.logger.info "Address param length: #{user_params[:address]&.length}"
    
    if @user.update(user_params)
      Rails.logger.info "User address after save: '#{@user.address}'"
      redirect_to profile_path, notice: 'Profil bol úspešne aktualizovaný.'
    else
      Rails.logger.error "Profile update failed: #{@user.errors.full_messages}"
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :phone, :address, :latitude, :longitude, :travel_radius, :marketing_consent)
  end
end
