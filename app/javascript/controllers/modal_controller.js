import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["backdrop", "dialog", "content"]
  static values = { 
    open: Boolean,
    size: { type: String, default: "md" }
  }

  connect() {
    this.element.addEventListener("keydown", this.handleEscape.bind(this))
    document.addEventListener("turbo:before-cache", this.close.bind(this))
  }

  disconnect() {
    this.element.removeEventListener("keydown", this.handleEscape.bind(this))
    document.removeEventListener("turbo:before-cache", this.close.bind(this))
  }

  open(event) {
    let content = null
    let size = this.sizeValue
    
    // Handle different ways of passing content
    if (event.detail?.content) {
      content = event.detail.content
      size = event.detail.size || size
    } else if (event.currentTarget) {
      // Get content from data attributes
      content = event.currentTarget.dataset.modalContent
      size = event.currentTarget.dataset.modalSize || size
    }
    
    if (content) {
      this.setContent(content)
    }
    
    if (size) {
      this.sizeValue = size
    }
    
    this.openValue = true
    this.element.classList.remove("hidden")
    document.body.classList.add("overflow-hidden")
    
    // Focus trap
    this.dialogTarget.focus()
    
    // Animate in
    requestAnimationFrame(() => {
      this.backdropTarget.classList.remove("opacity-0")
      this.dialogTarget.classList.remove("opacity-0", "scale-95")
      this.dialogTarget.classList.add("opacity-100", "scale-100")
    })
    
    // Prevent default link behavior
    if (event.preventDefault) {
      event.preventDefault()
    }
  }

  close() {
    this.openValue = false
    
    // Animate out
    this.backdropTarget.classList.add("opacity-0")
    this.dialogTarget.classList.remove("opacity-100", "scale-100")
    this.dialogTarget.classList.add("opacity-0", "scale-95")
    
    setTimeout(() => {
      this.element.classList.add("hidden")
      document.body.classList.remove("overflow-hidden")
      this.clearContent()
    }, 150)
  }

  backdropClick(event) {
    if (event.target === this.backdropTarget) {
      this.close()
    }
  }

  handleEscape(event) {
    if (event.key === "Escape" && this.openValue) {
      this.close()
    }
  }

  setContent(content) {
    this.contentTarget.innerHTML = content
  }

  clearContent() {
    this.contentTarget.innerHTML = ""
  }

  // Static method to open modal from anywhere
  static open(content, options = {}) {
    const modal = document.querySelector('[data-controller*="modal"]')
    if (modal) {
      const controller = modal.stimulusController || 
        (modal.stimulusController = new this())
      
      if (options.size) {
        controller.sizeValue = options.size
      }
      
      controller.open({ detail: { content } })
    }
  }

  // Static method to close modal from anywhere
  static close() {
    const modal = document.querySelector('[data-controller*="modal"]')
    if (modal && modal.stimulusController) {
      modal.stimulusController.close()
    }
  }
}