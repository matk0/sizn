desc "Run all tests (unit + system)"
task :test_all do
  puts "Running unit tests..."
  system("bin/rails test") || exit(1)
  
  puts "\nRunning system tests..."
  system("bin/rails test:system") || exit(1)
  
  puts "\n✅ All tests passed!"
end

# Alternative: Override default test task to include system tests
# Uncomment the lines below if you want `bin/rails test` to run system tests too
#
# Rake::Task["test"].enhance do
#   Rake::Task["test:system"].invoke
# end