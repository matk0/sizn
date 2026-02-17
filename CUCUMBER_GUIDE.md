# Cucumber BDD Testing Guide

This guide shows you how to run and work with the new Cucumber BDD testing framework.

## Quick Start

### Prerequisites
1. Make sure PostgreSQL is running:
   ```bash
   brew services start postgresql
   ```

2. Setup the test database:
   ```bash
   cd mitochondriac
   RAILS_ENV=test bundle exec rails db:create
   RAILS_ENV=test bundle exec rails db:migrate
   RAILS_ENV=test bundle exec rails db:seed
   ```

## Running Tests

### Basic Commands

```bash
# Run all Cucumber features
cucumber

# Run all features with progress output
cucumber --format progress

# Run specific feature file
cucumber features/user_management/profile.feature

# Run specific scenario by line number
cucumber features/user_management/profile.feature:11

# Dry run (check step definitions without executing)
cucumber --dry-run
```

### Running Tests by Tags

```bash
# Run all user management tests
cucumber --tags @user_management

# Run all interest-related tests
cucumber --tags @interests

# Run all seller functionality tests
cucumber --tags @seller

# Run all JavaScript tests (slower but more comprehensive)
cucumber --tags @javascript

# Run all non-JavaScript tests (faster)
cucumber --tags "not @javascript"

# Run integration tests only
cucumber --tags @integration

# Run UI tests only
cucumber --tags @ui

# Run matching tests only
cucumber --tags @matching
```

### Output Formats

```bash
# HTML report
cucumber --format html --out cucumber_report.html

# JSON output
cucumber --format json --out cucumber_report.json

# Progress format (faster output)
cucumber --format progress

# Pretty format (default, human readable)
cucumber --format pretty
```

### Parallel Execution

```bash
# Run tests in parallel (requires parallel_tests gem)
bundle exec parallel_cucumber features/

# Run with specific number of processes
bundle exec parallel_cucumber -n 4 features/
```

## Feature Files Overview

### 📁 User Management (`features/user_management/`)
- `profile.feature` - User profile management and editing
- `dashboard.feature` - User dashboard functionality

### 📁 Interest System (`features/interests/`)
- `selling_interest.feature` - Creating and managing sell interests
- `matching.feature` - Interest matching between buyers and sellers  
- `removing_interest.feature` - Removing user interests
- `interest_form.feature` - Interest form modal interactions

### 📁 UI Components (`features/ui/`)
- `modal_interaction.feature` - Modal system testing with URL navigation

### 📁 Seller Features (`features/seller/`)
- `onboarding.feature` - Seller onboarding and store creation

### 📁 Integration (`features/integration/`)
- `google_places.feature` - Google Places API integration

## Available Tags

- `@user_management` - User profile and dashboard features
- `@interests` - All interest-related functionality
- `@seller` - Seller and store management features
- `@ui` - User interface components
- `@integration` - Third-party integrations
- `@javascript` - Tests requiring JavaScript execution (slower)
- `@matching` - Interest matching specific tests

## Example Workflows

### Development Workflow
```bash
# Quick smoke test (non-JS tests only)
cucumber --tags "not @javascript"

# Test specific feature you're working on
cucumber features/seller/onboarding.feature

# Full test suite
cucumber
```

### CI/CD Workflow
```bash
# Run all tests with detailed output
cucumber --format progress --format html --out cucumber_report.html

# Run with JUnit format for CI systems
cucumber --format junit --out cucumber_results.xml
```

### Debugging Failed Tests
```bash
# Run specific failing scenario
cucumber features/user_management/profile.feature:25

# Run with verbose output
cucumber --verbose features/user_management/profile.feature

# Dry run to check step definitions
cucumber --dry-run features/user_management/profile.feature
```

## Test Structure

Each feature file follows this structure:

```gherkin
@tag1 @tag2
Feature: Feature Name
  As a [role]
  I want [goal]
  So that [benefit]

  Background:
    Given [common setup steps]
    
  Scenario: Scenario Name
    Given [preconditions]
    When [actions]
    Then [expected outcomes]
```

## Screenshots and Debugging

- Screenshots are automatically captured on test failures
- Screenshots are saved in `tmp/capybara/`
- Use `save_screenshot("filename.png")` in step definitions for debugging

## Tips for Writing New Tests

1. **Use existing step definitions** - Check `features/step_definitions/` before creating new ones
2. **Follow naming conventions** - Use descriptive scenario names
3. **Tag appropriately** - Add relevant tags for easy filtering
4. **Use Background** - Put common setup in Background sections
5. **Slovak language support** - Tests work with Slovak UI text

## Performance Notes

- JavaScript tests (`@javascript`) are slower but more comprehensive
- Non-JavaScript tests are faster and suitable for quick feedback
- Use `--tags "not @javascript"` for rapid development cycles
- Consider parallel execution for large test suites

## Integration with Existing Tests

The Cucumber tests complement the existing Rails test suite:

```bash
# Run traditional Rails tests
bundle exec rails test

# Run Cucumber BDD tests  
cucumber

# Run both
bundle exec rails test && cucumber
```

Both testing approaches are maintained and serve different purposes:
- **Rails tests**: Fast unit and integration tests
- **Cucumber tests**: Human-readable acceptance tests and stakeholder communication