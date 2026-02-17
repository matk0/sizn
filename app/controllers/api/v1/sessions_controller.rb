module Api
  module V1
    class SessionsController < BaseController
      
      def create
        action = params[:action_type] || 'register'
        
        if action == 'login'
          handle_login
        else
          handle_registration
        end
      end

      def destroy
        # For now, we don't need to invalidate tokens on the server side
        # since we're using simple tokens. In production, you'd want to 
        # maintain a blacklist or use JWT with short expiration times.
        render json: { message: 'Úspešne odhlásený' }, status: :ok
      end
      
      private
      
      def handle_login
        login_params = params.require(:user).permit(:email, :password)
        
        user = User.find_by(email: login_params[:email])
        
        if user && user.valid_password?(login_params[:password])
          token = generate_auth_token(user)
          
          render json: {
            user: {
              id: user.id,
              name: user.name,
              email: user.email,
              phone: user.phone
            },
            authToken: token
          }, status: :ok
        else
          render json: { 
            error: 'Neplatné prihlasovacie údaje' 
          }, status: :unauthorized
        end
      end
      
      def handle_registration
        user_params = params.require(:user).permit(:name, :email, :phone, :password, :password_confirmation)
        
        # Try to find existing user by email
        user = User.find_by(email: user_params[:email])
        
        if user
          render json: { 
            error: 'Používateľ s týmto emailom už existuje' 
          }, status: :unprocessable_entity
          return
        end
        
        # Create new user with provided password
        user = User.create!(
          name: user_params[:name],
          email: user_params[:email],
          phone: user_params[:phone],
          password: user_params[:password],
          password_confirmation: user_params[:password_confirmation]
        )
        
        # Generate authentication token (simplified approach)
        token = generate_auth_token(user)
        
        render json: {
          user: {
            id: user.id,
            name: user.name,
            email: user.email,
            phone: user.phone
          },
          authToken: token
        }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { 
          error: 'Chyba pri vytváraní účtu', 
          details: e.record.errors.full_messages 
        }, status: :unprocessable_entity
      end
      
      def generate_auth_token(user)
        # Simple token generation - in production, use JWT or similar
        "#{user.id}:#{user.email}:#{Time.current.to_i}"
      end
    end
  end
end