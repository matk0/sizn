class InterestMatchingJob < ApplicationJob
  queue_as :default

  def perform(interest_id)
    interest = Interest.find_by(id: interest_id)
    return unless interest

    Rails.logger.info "Finding matches for interest #{interest.id} (#{interest.interest_type}) for food #{interest.food.name}"
    
    matches = InterestMatchingService.find_matches_for(interest)
    
    if matches.any?
      Rails.logger.info "Created #{matches.count} new matches for interest #{interest.id}"
    else
      Rails.logger.info "No matches found for interest #{interest.id}"
    end
    
    matches
  rescue ActiveRecord::RecordNotFound => e
    Rails.logger.error "Interest not found: #{e.message}"
  rescue StandardError => e
    Rails.logger.error "Error in InterestMatchingJob: #{e.message}"
    raise e
  end
end
