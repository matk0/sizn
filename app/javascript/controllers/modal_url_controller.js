import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal", "backdrop", "dialog", "content"]
  static values = { 
    open: Boolean,
    size: { type: String, default: "md" },
    url: String
  }

  connect() {
    this.element.addEventListener("keydown", this.handleEscape.bind(this))
    document.addEventListener("turbo:before-cache", this.close.bind(this))
    
    // Handle browser back/forward buttons
    this.boundHandlePopState = this.handlePopState.bind(this)
    window.addEventListener("popstate", this.boundHandlePopState)
    
    // Store the original URL when controller connects
    this.originalUrl = window.location.href
    
    // Check if we should open on page load based on URL
    this.checkInitialState()
  }

  disconnect() {
    this.element.removeEventListener("keydown", this.handleEscape.bind(this))
    document.removeEventListener("turbo:before-cache", this.close.bind(this))
    window.removeEventListener("popstate", this.boundHandlePopState)
  }

  checkInitialState() {
    // Check if current URL matches a modal pattern
    const currentPath = window.location.pathname
    
    // Look for modal patterns like /foods/1/interests/new
    const modalPatterns = [
      /\/foods\/\d+\/interests\/new/,
      /\/foods\/\d+\/interests\/\d+/,
      /\/foods\/\d+\/register_interest/,
      // Add more modal patterns here as needed
    ]
    
    const isModalUrl = modalPatterns.some(pattern => pattern.test(currentPath))
    
    if (isModalUrl) {
      // Store the modal URL and open modal
      this.urlValue = currentPath
      this.openFromUrl()
    }
  }

  async openFromUrl() {
    // Open modal from URL without an event (used for direct URL access)
    await this.fetchAndShowModal(this.urlValue)
  }

  async open(event) {
    // Prevent default link behavior first
    if (event && event.preventDefault) {
      event.preventDefault()
    }
    
    let content = null
    let size = this.sizeValue
    let url = null
    
    // Handle different ways of passing content and URL
    if (event.detail?.content) {
      content = event.detail.content
      size = event.detail.size || size
      url = event.detail.url
    } else if (event.currentTarget) {
      // Get content from data attributes
      content = event.currentTarget.dataset.modalContent
      size = event.currentTarget.dataset.modalSize || size
      url = event.currentTarget.dataset.modalUrl
    }
    
    if (size) {
      this.sizeValue = size
    }

    if (url) {
      this.urlValue = url
      
      // Update browser URL using pushState
      this.pushUrlState(url)
      
      // Fetch and show modal
      await this.fetchAndShowModal(url)
    }
  }

  async fetchAndShowModal(url) {
    let content = null
    
    try {
      const separator = url.includes('?') ? '&' : '?'
      const response = await fetch(url + separator + 'modal=true', {
        headers: {
          'Accept': 'text/html',
          'X-Requested-With': 'XMLHttpRequest'
        }
      })
      content = await response.text()
    } catch (error) {
      console.error('Error fetching modal content:', error)
      content = '<p>Error loading content</p>'
    }
    
    if (content) {
      this.setContent(content)
    }
    
    this.openValue = true
    this.showModal()
  }

  pushUrlState(url) {
    // Store current URL as the return URL if not already stored
    if (!this.returnUrl) {
      this.returnUrl = window.location.href
    }
    
    // Push new state to browser history
    window.history.pushState(
      { modal: true, returnUrl: this.returnUrl },
      '',
      url
    )
  }

  close() {
    this.openValue = false
    this.hideModal()
    
    // Restore previous URL
    this.restoreUrl()
  }

  showModal() {
    this.modalTarget.classList.remove("hidden")
    document.body.classList.add("overflow-hidden")
    
    // Focus trap
    this.dialogTarget.focus()
    
    // Animate in
    requestAnimationFrame(() => {
      this.backdropTarget.classList.remove("opacity-0")
      this.dialogTarget.classList.remove("opacity-0", "scale-95")
      this.dialogTarget.classList.add("opacity-100", "scale-100")
    })
  }

  hideModal() {
    // Animate out
    this.backdropTarget.classList.add("opacity-0")
    this.dialogTarget.classList.remove("opacity-100", "scale-100")
    this.dialogTarget.classList.add("opacity-0", "scale-95")
    
    setTimeout(() => {
      this.modalTarget.classList.add("hidden")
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

  restoreUrl() {
    if (this.returnUrl && this.returnUrl !== window.location.href) {
      // Use replaceState to go back to the original URL
      window.history.replaceState(
        { modal: false },
        '',
        this.returnUrl
      )
    }
    
    // Clear the return URL
    this.returnUrl = null
  }

  // Handle browser back/forward buttons
  handlePopState(event) {
    const currentPath = window.location.pathname
    const modalPatterns = [
      /\/foods\/\d+\/interests\/new/,
      /\/foods\/\d+\/interests\/\d+/,
      /\/foods\/\d+\/register_interest/,
      // Add more modal patterns here as needed
    ]
    
    const isModalUrl = modalPatterns.some(pattern => pattern.test(currentPath))
    
    if (isModalUrl && !this.openValue) {
      // User navigated to a modal URL, open the modal
      this.urlValue = currentPath
      this.openFromUrl()
    } else if (!isModalUrl && this.openValue) {
      // User navigated away from modal URL, close the modal
      this.openValue = false
      this.hideModal()
    }
  }

  setContent(content) {
    this.contentTarget.innerHTML = content
  }

  clearContent() {
    this.contentTarget.innerHTML = ""
    this.urlValue = ""
  }

  getParentUrl() {
    if (this.hasUrlValue) {
      // Extract parent URL from modal URL
      // e.g., /foods/1/interests/new -> /foods/1
      const pathParts = this.urlValue.split('/')
      return pathParts.slice(0, -2).join('/') || '/'
    }
    return '/'
  }
}