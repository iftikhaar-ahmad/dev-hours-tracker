import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["drawer", "overlay"]

  connect() {
    this.boundEscape = this.handleEscape.bind(this)
    window.addEventListener("keydown", this.boundEscape)
  }

  disconnect() {
    window.removeEventListener("keydown", this.boundEscape)
  }

  toggleDrawer() {
    this.drawerTarget.classList.toggle("hidden")
    this.overlayTarget.classList.toggle("hidden")
  }

  closeDrawer() {
    this.drawerTarget.classList.add("hidden")
    this.overlayTarget.classList.add("hidden")
  }

  handleEscape(event) {
    if (event.key === "Escape") this.closeDrawer()
  }
}
