import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { timeout: { type: Number, default: 4500 } }

  connect() {
    this.element.classList.add("toast-enter")
    requestAnimationFrame(() => {
      requestAnimationFrame(() => {
        setTimeout(() => this.element.classList.add("toast-enter-active"), 40)
      })
    })
    this.dismissTimer = setTimeout(() => this.dismiss(), this.timeoutValue)
  }

  disconnect() {
    if (this.dismissTimer) clearTimeout(this.dismissTimer)
  }

  close(event) {
    event.preventDefault()
    this.dismiss()
  }

  dismiss() {
    this.element.classList.remove("toast-enter", "toast-enter-active")
    this.element.classList.add("toast-leave")
    setTimeout(() => this.element.remove(), 220)
  }
}
