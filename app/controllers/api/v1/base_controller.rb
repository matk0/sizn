module Api
  module V1
    class BaseController < ActionController::API
      # API controllers don't need CSRF protection
      # They use token-based authentication instead
      
      # Handle CORS if needed
      before_action :set_cors_headers
      
      # Handle OPTIONS requests for CORS preflight
      before_action :handle_options_request
      
      # Add token authentication
      attr_reader :current_user
      
      private
      
      def set_cors_headers
        response.set_header('Access-Control-Allow-Origin', '*')
        response.set_header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
        response.set_header('Access-Control-Allow-Headers', 'Content-Type, Authorization')
      end
      
      def handle_options_request
        if request.request_method == 'OPTIONS'
          head :ok
        end
      end
      
      def authenticate_user!
        token = extract_token_from_header
        
        if token.blank?
          render json: { error: 'Chýba autentifikačný token' }, status: :unauthorized
          return
        end
        
        @current_user = authenticate_token(token)
        
        unless @current_user
          render json: { error: 'Neplatný autentifikačný token' }, status: :unauthorized
          return
        end
      end
      
      def extract_token_from_header
        auth_header = request.headers['Authorization']
        return nil unless auth_header
        
        # Extract token from "Bearer TOKEN" format
        auth_header.split(' ').last if auth_header.start_with?('Bearer ')
      end
      
      def authenticate_token(token)
        # Parse the simple token format: "user_id:email:timestamp"
        parts = token.split(':')
        return nil unless parts.length == 3
        
        user_id, email, timestamp = parts
        user = User.find_by(id: user_id, email: email)
        
        # Verify token is not too old (24 hours)
        token_time = Time.at(timestamp.to_i)
        return nil if token_time < 24.hours.ago
        
        user
      rescue StandardError
        nil
      end
    end
  end
end