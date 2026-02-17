module FormHelper
  # Helper method to generate form fields with consistent error styling
  def form_field(form, field_name, label_text, field_type = :text_field, options = {})
    model = form.object
    has_error = model.errors[field_name].any?
    
    # Extract field options and HTML options
    field_options = options[:field_options] || {}
    html_options = options[:html_options] || {}
    
    # Add error styling classes
    base_classes = "form-field"
    error_classes = has_error ? "form-field-error" : ""
    html_options[:class] = "#{base_classes} #{error_classes} #{html_options[:class]}".strip
    
    content_tag :div, class: "form-group" do
      label_html = form.label field_name, label_text, class: "form-label"
      
      field_html = case field_type
                  when :text_field
                    form.text_field field_name, html_options.merge(field_options)
                  when :email_field
                    form.email_field field_name, html_options.merge(field_options)
                  when :password_field
                    form.password_field field_name, html_options.merge(field_options)
                  when :telephone_field
                    form.telephone_field field_name, html_options.merge(field_options)
                  when :text_area
                    form.text_area field_name, html_options.merge(field_options)
                  when :select
                    form.select field_name, field_options[:options], field_options[:select_options] || {}, html_options
                  else
                    form.text_field field_name, html_options.merge(field_options)
                  end
      
      error_html = if has_error
                    content_tag :span, model.errors[field_name].first, class: "form-error-message"
                  else
                    ""
                  end
      
      "#{label_html}#{field_html}#{error_html}".html_safe
    end
  end
  
  # Simplified helper for common field types
  def text_field_with_errors(form, field_name, label_text, options = {})
    form_field(form, field_name, label_text, :text_field, options)
  end
  
  def email_field_with_errors(form, field_name, label_text, options = {})
    form_field(form, field_name, label_text, :email_field, options)
  end
  
  def password_field_with_errors(form, field_name, label_text, options = {})
    form_field(form, field_name, label_text, :password_field, options)
  end
  
  def telephone_field_with_errors(form, field_name, label_text, options = {})
    form_field(form, field_name, label_text, :telephone_field, options)
  end
  
  def text_area_with_errors(form, field_name, label_text, options = {})
    form_field(form, field_name, label_text, :text_area, options)
  end
  
  # Helper for displaying standalone error messages
  def error_message_for(model, field_name)
    return "" unless model.errors[field_name].any?
    
    content_tag :span, model.errors[field_name].first, class: "form-error-message"
  end
  
  # Helper to check if a field has errors
  def field_has_errors?(model, field_name)
    model.errors[field_name].any?
  end
  
  # Helper to get CSS classes for a field based on error state
  def field_css_classes(model, field_name, base_classes = "form-field")
    has_error = model.errors[field_name].any?
    error_classes = has_error ? "form-field-error" : ""
    
    "#{base_classes} #{error_classes}".strip
  end
end