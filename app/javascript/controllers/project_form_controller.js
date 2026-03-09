import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["projectType", "closedScopeFields", "scheduledHint", "startDate", "deadline"]

  connect() {
    this.sync()
  }

  sync() {
    const isScheduled = this.projectTypeValue === "scheduled"

    this.closedScopeFieldsTarget.classList.toggle("hidden", isScheduled)
    this.scheduledHintTarget.classList.toggle("hidden", !isScheduled)

    this.startDateTarget.disabled = isScheduled
    this.deadlineTarget.disabled = isScheduled
  }

  get projectTypeValue() {
    return this.hasProjectTypeTarget ? this.projectTypeTarget.value : ""
  }
}
