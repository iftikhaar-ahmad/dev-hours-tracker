import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  visit(event) {
    if (this.shouldIgnore(event.target)) return
    this.navigate()
  }

  visitFromKeyboard(event) {
    if (!["Enter", " "].includes(event.key)) return
    event.preventDefault()
    this.navigate()
  }

  navigate() {
    if (!this.hasUrlValue) return
    window.location.href = this.urlValue
  }

  shouldIgnore(target) {
    return Boolean(target.closest("a, button, input, select, textarea, form, label"))
  }
}
