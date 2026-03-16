import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "label"]

  toggle() {
    if (!this.hasInputTarget) return

    const isHidden = this.inputTarget.type === "password"
    this.inputTarget.type = isHidden ? "text" : "password"

    if (this.hasLabelTarget) {
      this.labelTarget.textContent = isHidden ? "Hide" : "Show"
    }
  }
}
