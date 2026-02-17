json.extract! food, :id, :name, :kind, :harvest_months, :storage_months
json.image food.image.present? ? asset_url(food.image) : nil
json.interests food.interests.recent do |interest|
  json.extract! interest, :id, :name, :created_at
end