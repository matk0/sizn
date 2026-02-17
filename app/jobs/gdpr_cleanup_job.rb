class GdprCleanupJob < ApplicationJob
  queue_as :default
  
  def perform
    Rails.logger.info "Starting GDPR cleanup job..."
    
    # Clean up expired password reset tokens (older than 6 hours)
    expired_tokens_count = User.where('reset_password_sent_at < ?', 6.hours.ago)
                              .where.not(reset_password_token: nil)
                              .update_all(
                                reset_password_token: nil, 
                                reset_password_sent_at: nil
                              )
    
    Rails.logger.info "Cleaned up #{expired_tokens_count} expired password reset tokens"
    
    # Find users whose data retention period has expired
    users_to_anonymize = User.with_expired_retention
                            .not_anonymized
                            .where('anonymized_at IS NULL')
    
    anonymized_count = 0
    users_to_anonymize.find_each do |user|
      begin
        user.anonymize!
        anonymized_count += 1
        Rails.logger.info "Anonymized user ID: #{user.id}"
      rescue => e
        Rails.logger.error "Failed to anonymize user ID: #{user.id}, Error: #{e.message}"
      end
    end
    
    Rails.logger.info "Anonymized #{anonymized_count} users with expired data retention"
    
    # Find and anonymize inactive accounts (no activity for 2 years)
    inactive_users = User.inactive_accounts
                        .not_anonymized
                        .where('anonymized_at IS NULL')
    
    inactive_anonymized_count = 0
    inactive_users.find_each do |user|
      begin
        # Update data retention date to expired
        user.update!(data_retention_date: 1.day.ago)
        user.anonymize!
        inactive_anonymized_count += 1
        Rails.logger.info "Anonymized inactive user ID: #{user.id}"
      rescue => e
        Rails.logger.error "Failed to anonymize inactive user ID: #{user.id}, Error: #{e.message}"
      end
    end
    
    Rails.logger.info "Anonymized #{inactive_anonymized_count} inactive users"
    
    Rails.logger.info "GDPR cleanup job completed. Total actions: #{expired_tokens_count + anonymized_count + inactive_anonymized_count}"
    
    # Return summary for monitoring
    {
      expired_tokens_cleaned: expired_tokens_count,
      users_anonymized: anonymized_count,
      inactive_users_anonymized: inactive_anonymized_count,
      total_actions: expired_tokens_count + anonymized_count + inactive_anonymized_count,
      completed_at: Time.current
    }
  end
end