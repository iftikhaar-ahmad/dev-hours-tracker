import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { delay: { type: Number, default: 250 } }

  connect() {
    this.timeout = null
  }

  disconnect() {
    if (this.timeout) clearTimeout(this.timeout)
  }

  queueSubmit() {
    if (this.timeout) clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.submit(), this.delayValue)
  }

  submitNow() {
    if (this.timeout) clearTimeout(this.timeout)
    this.submit()
  }

  clear(event) {
    event.preventDefault()
    if (this.timeout) clearTimeout(this.timeout)
    this.element.reset()
    this.submit()
  }

  submit() {
    this.element.requestSubmit()
  }
}
