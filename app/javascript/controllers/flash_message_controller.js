import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["message"]

  connect() {
    // Auto-dismiss after 3 seconds
    setTimeout(() => {
      this.dismiss()
    }, 3000)
  }

  dismiss() {
    this.messageTarget.classList.add("slide-out")
    
    // Remove the element after animation completes
    setTimeout(() => {
      this.messageTarget.remove()
    }, 300)
  }
}