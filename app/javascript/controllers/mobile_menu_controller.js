import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "openButton", "closeButton"]

  connect() {
    // Ensure menu is hidden on connect
    this.hideMenu()
  }

  toggle() {
    if (this.menuTarget.classList.contains('hidden')) {
      this.showMenu()
    } else {
      this.hideMenu()
    }
  }

  showMenu() {
    this.menuTarget.classList.remove('hidden')
    this.openButtonTarget.classList.add('hidden')
    this.closeButtonTarget.classList.remove('hidden')
    
    // Add body scroll lock
    document.body.style.overflow = 'hidden'
  }

  hideMenu() {
    this.menuTarget.classList.add('hidden')
    this.openButtonTarget.classList.remove('hidden')
    this.closeButtonTarget.classList.add('hidden')
    
    // Remove body scroll lock
    document.body.style.overflow = ''
  }

  // Hide menu when clicking outside or on escape
  disconnect() {
    document.body.style.overflow = ''
  }

  // Handle escape key
  handleKeydown(event) {
    if (event.key === 'Escape') {
      this.hideMenu()
    }
  }
}