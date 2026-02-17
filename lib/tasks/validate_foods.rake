namespace :foods do
  desc "Validate harvest_months and storage_months for overlap and valid ranges"
  task validate: :environment do
    puts "Validating harvest_months and storage_months..."
    puts "=" * 50
    
    violations = []
    
    # Check seeds.rb data
    puts "Checking seeds.rb data structure..."
    seeds_file = Rails.root.join('db', 'seeds.rb')
    if File.exist?(seeds_file)
      seeds_content = File.read(seeds_file)
      food_records = extract_food_records_from_seeds(seeds_content)
      
      food_records.each_with_index do |record, index|
        line_number = get_line_number_for_record(seeds_content, index)
        validate_record(record, "seeds.rb:#{line_number}", violations)
      end
    end
    
    # Check Food database records
    puts "\nChecking Food database records..."
    Food.find_each do |food|
      record_data = {
        name: food.name,
        harvest_months: food.harvest_months || [],
        storage_months: food.storage_months || []
      }
      validate_record(record_data, "Food ID #{food.id} (#{food.name})", violations)
    end
    
    # Print results
    puts "\n" + "=" * 50
    if violations.empty?
      puts "✅ No violations found! All records have valid month ranges with no overlaps."
    else
      puts "❌ Found #{violations.size} violation(s):"
      violations.each do |violation|
        puts "  - #{violation}"
      end
    end
    puts "=" * 50
  end
  
  private
  
  def extract_food_records_from_seeds(content)
    records = []
    
    # Extract the Food.create! array content
    food_create_match = content.match(/Food\.create!\(\[(.*?)\]\)/m)
    return records unless food_create_match
    
    food_array_content = food_create_match[1]
    
    # Split by hash boundaries and extract each record
    food_array_content.scan(/\{([^}]+)\}/) do |match|
      record_content = match[0]
      record = parse_food_record(record_content)
      records << record if record
    end
    
    records
  end
  
  def parse_food_record(record_content)
    record = {}
    
    # Extract name
    if name_match = record_content.match(/name:\s*"([^"]+)"/)
      record[:name] = name_match[1]
    end
    
    # Extract harvest_months
    if harvest_match = record_content.match(/harvest_months:\s*\[\s*([^\]]*)\s*\]/)
      months_str = harvest_match[1]
      record[:harvest_months] = months_str.split(',').map(&:strip).map(&:to_i).reject(&:zero?)
    else
      record[:harvest_months] = []
    end
    
    # Extract storage_months
    if storage_match = record_content.match(/storage_months:\s*\[\s*([^\]]*)\s*\]/)
      months_str = storage_match[1]
      record[:storage_months] = months_str.split(',').map(&:strip).map(&:to_i).reject(&:zero?)
    else
      record[:storage_months] = []
    end
    
    record[:name] ? record : nil
  end
  
  def get_line_number_for_record(content, record_index)
    lines = content.lines
    current_record = 0
    
    lines.each_with_index do |line, line_index|
      if line.include?('name:') && line.include?('"')
        return line_index + 1 if current_record == record_index
        current_record += 1
      end
    end
    
    "unknown"
  end
  
  def validate_record(record, source, violations)
    harvest_months = record[:harvest_months] || []
    storage_months = record[:storage_months] || []
    name = record[:name] || "unknown"
    
    # Check if months are in valid range (1-12)
    invalid_harvest = harvest_months.reject { |m| m.between?(1, 12) }
    invalid_storage = storage_months.reject { |m| m.between?(1, 12) }
    
    unless invalid_harvest.empty?
      violations << "#{source}: '#{name}' has invalid harvest_months: #{invalid_harvest.join(', ')}"
    end
    
    unless invalid_storage.empty?
      violations << "#{source}: '#{name}' has invalid storage_months: #{invalid_storage.join(', ')}"
    end
    
    # Check for overlaps between harvest and storage months
    overlapping_months = harvest_months & storage_months
    unless overlapping_months.empty?
      violations << "#{source}: '#{name}' has overlapping months: #{overlapping_months.join(', ')} (present in both harvest_months and storage_months)"
    end
  end
end
