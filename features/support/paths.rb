# Additional path helper methods

module PathHelpers
  def current_path_with_params
    URI.parse(current_url).request_uri
  end
  
  def path_without_params(path)
    URI.parse(path).path
  end
end

World(PathHelpers)