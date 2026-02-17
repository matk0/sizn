module Api
  module V1
    class InterestsController < BaseController
      before_action :set_food
      before_action :authenticate_user_from_token
      
      def create
        @interest = @food.interests.build(interest_params)
        @interest.user = @current_user
        
        if @interest.save
          render json: @interest, status: :created
        else
          render json: { errors: @interest.errors }, status: :unprocessable_entity
        end
      end
      
      private
      
      def set_food
        @food = Food.find(params[:food_id])
      end
      
      def authenticate_user_from_token
        auth_token = request.headers['Authorization']&.split(' ')&.last
        
        if auth_token.blank?
          render json: { error: 'Authentication token required' }, status: :unauthorized
          return
        end
        
        # Parse the simple token format: "user_id:email:timestamp"
        user_id, email, timestamp = auth_token.split(':')
        
        @current_user = User.find_by(id: user_id, email: email)
        
        if @current_user.nil?
          render json: { error: 'Invalid authentication token' }, status: :unauthorized
          return
        end
      end
      
      def interest_params
        params.require(:interest).permit(:name, :interest_type)
      end
    end
  end
end