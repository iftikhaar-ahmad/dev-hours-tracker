import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { dark: { type: Boolean, default: false } }
  static targets = ["toggle"]

  connect() {
    this.boundToggle = this.toggle.bind(this)
    if (this.hasToggleTarget) this.toggleTarget.addEventListener("click", this.boundToggle)

    const persisted = localStorage.getItem("devtrack-dark-mode")
    if (persisted !== null) {
      this.darkValue = persisted === "true"
    }
    this.apply()
  }

  disconnect() {
    if (this.hasToggleTarget) this.toggleTarget.removeEventListener("click", this.boundToggle)
  }

  toggle() {
    this.darkValue = !this.darkValue
    localStorage.setItem("devtrack-dark-mode", this.darkValue)
    this.apply()
  }

  apply() {
    document.documentElement.classList.toggle("dark", this.darkValue)
    document.documentElement.classList.toggle("theme-dark", this.darkValue)
    this.element.classList.toggle("theme-dark", this.darkValue)
  }
}
