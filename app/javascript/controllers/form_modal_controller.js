import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  async submit(event) {
    event.preventDefault()
    
    const form = event.target
    const formData = new FormData(form)
    
    try {
      const response = await fetch(form.action, {
        method: form.method,
        body: formData,
        headers: {
          'Accept': 'text/html',
          'X-Requested-With': 'XMLHttpRequest'
        }
      })
      
      if (response.redirected) {
        // Handle redirect - this is the success case
        console.log('Form submission successful, redirecting to:', response.url)
        window.location.href = response.url
      } else if (response.ok) {
        // Handle successful response that returns content (validation errors)
        const errorData = await response.text()
        const modal = document.querySelector('[data-controller*="modal-url"]')
        if (modal) {
          const modalController = this.application.getControllerForElementAndIdentifier(modal, "modal-url")
          if (modalController) {
            modalController.setContent(errorData)
          }
        }
      } else {
        // Handle other errors
        console.error('Form submission failed:', response.status)
        alert('Nastala chyba. Skúste to prosím znovu.')
      }
    } catch (error) {
      console.error('Error submitting form:', error)
      alert('Nastala chyba. Skúste to prosím znovu.')
    }
  }

  closeModal() {
    const modal = document.querySelector('[data-controller*="modal-url"]')
    if (modal) {
      const modalController = this.application.getControllerForElementAndIdentifier(modal, "modal-url")
      if (modalController) {
        modalController.close()
      }
    }
  }
}