module ModalHelper
  def modal_size_classes(size)
    case size.to_s
    when 'sm'
      'sm:my-8 sm:w-full sm:max-w-lg'
    when 'md'
      'sm:my-8 sm:w-full sm:max-w-2xl'
    when 'lg'
      'sm:my-8 sm:w-full sm:max-w-4xl'
    when 'xl'
      'sm:my-8 sm:w-full sm:max-w-6xl'
    when 'full'
      'sm:my-8 sm:w-full sm:max-w-7xl'
    else
      'sm:my-8 sm:w-full sm:max-w-2xl'
    end
  end

  def open_modal_button(text, content_partial: nil, content: nil, size: 'md', **options)
    button_options = {
      data: {
        action: "click->modal#open",
        modal_content: content || render(content_partial),
        modal_size: size
      }
    }.deep_merge(options)

    button_to text, "#", button_options
  end

  def open_modal_link(text, content_partial: nil, content: nil, size: 'md', **options)
    link_options = {
      data: {
        action: "click->modal#open",
        modal_content: content || render(content_partial),
        modal_size: size
      }
    }.deep_merge(options)

    link_to text, "#", link_options
  end

  # JavaScript helper to open modal with content
  def open_modal_js(content, size: 'md')
    javascript_tag do
      raw <<~JS
        document.addEventListener('DOMContentLoaded', function() {
          const modalController = document.querySelector('[data-controller*="modal"]');
          if (modalController) {
            modalController.dispatchEvent(new CustomEvent('modal:open', {
              detail: { 
                content: `#{j content}`,
                size: '#{size}'
              }
            }));
          }
        });
      JS
    end
  end
end