# Selectors for common page elements

module HtmlSelectorsHelpers
  def selector_for(locator)
    case locator
    when "the modal"
      '[data-modal-url-target="modal"]'
    when "the modal content"
      '[data-modal-url-target="content"]'
    when "the navigation"
      'nav.navbar'
    when "the dashboard"
      '.dashboard-container'
    when /^the "(.*)" section$/
      ".#{$1.downcase.gsub(' ', '-')}-section"
    else
      raise "Can't find mapping for \"#{locator}\""
    end
  end
end

World(HtmlSelectorsHelpers)