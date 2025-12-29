import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    delay: { type: Number, default: 5000 }
  }

  connect() {
    this.timeoutId = setTimeout(() => {
      this.close()
    }, this.delayValue)
  }

  disconnect() {
    if (this.timeoutId) {
      clearTimeout(this.timeoutId)
    }
  }

  close() {
    this.element.classList.add('opacity-0', 'translate-y-2')
    
    setTimeout(() => {
      this.element.remove()
    }, 300)
  }
}