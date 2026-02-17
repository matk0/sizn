# Google Places API configuration
Rails.application.configure do
  # Set the Google Places API key
  # You can set this in Rails credentials or as an environment variable
  config.google_places_api_key = Rails.application.credentials.dig(:google, :places_api_key) || 
                                 ENV['GOOGLE_PLACES_API_KEY']
  
  # Log the API key configuration status (but not the key itself for security)
  if config.google_places_api_key.present?
    Rails.logger.info "Google Places API key configured successfully"
  else
    Rails.logger.warn "Google Places API key is not configured. Location features will not work."
  end
end