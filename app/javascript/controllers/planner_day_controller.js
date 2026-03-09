import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    dateLabel: String,
    scheduledJson: String,
    deadlinesJson: String
  }

  visit(event) {
    if (this.shouldIgnore(event.target)) return
    this.openDetails()
  }

  visitFromKeyboard(event) {
    if (!["Enter", " "].includes(event.key)) return
    event.preventDefault()
    this.openDetails()
  }

  openDetails() {
    this.dispatch("open", {
      bubbles: true,
      detail: {
        source: this.element,
        dateLabel: this.dateLabelValue,
        scheduled: this.parseProjects(this.scheduledJsonValue),
        deadlines: this.parseProjects(this.deadlinesJsonValue)
      }
    })
  }

  shouldIgnore(target) {
    return Boolean(target.closest("a, button, input, select, textarea, form, label"))
  }

  parseProjects(raw) {
    if (!raw) return []

    try {
      const parsed = JSON.parse(raw)
      return Array.isArray(parsed) ? parsed : []
    } catch (_error) {
      return []
    }
  }
}
