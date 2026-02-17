# GDPR Configuration and Scheduled Jobs

Rails.application.configure do
  # Schedule GDPR cleanup job to run daily at 3 AM
  # This will be handled by Solid Queue in production
  
  if Rails.env.production?
    # In production, you should set up a cron job or use Solid Queue's recurring jobs
    # Example cron entry:
    # 0 3 * * * cd /path/to/app && bundle exec rails runner "GdprCleanupJob.perform_later"
    
    Rails.logger.info "GDPR: Production environment - set up cron job for daily cleanup"
  elsif Rails.env.development?
    # In development, you can manually run: GdprCleanupJob.perform_now
    Rails.logger.info "GDPR: Development environment - manually run GdprCleanupJob.perform_now when needed"
  end
end

# GDPR Constants
module Gdpr
  # Data retention periods
  DATA_RETENTION_PERIOD = 2.years
  PASSWORD_RESET_TOKEN_EXPIRY = 6.hours
  INACTIVE_ACCOUNT_THRESHOLD = 2.years
  
  # Business information for legal documents
  BUSINESS_INFO = {
    name: "Matej Lukášik",
    ico: "50113801",
    address: "Ulica Hlboká 5943/14, 917 01 Trnava",
    email: "info@sizn.sk",
    gdpr_email: "gdpr@sizn.sk",
    privacy_email: "privacy@sizn.sk"
  }.freeze
end