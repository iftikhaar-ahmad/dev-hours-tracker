import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["project", "ticketSelect", "ticketOption", "hours"]

  connect() {
    this.syncTickets()
  }

  syncTickets() {
    const projectId = this.projectTarget.value
    const selectedValue = this.ticketSelectTarget.value
    let selectedIsVisible = false

    this.ticketOptionTargets.forEach((option) => {
      const optionProjectId = option.dataset.projectId
      const visible = option.value === "" || optionProjectId === projectId
      option.hidden = !visible
      if (visible && option.value === selectedValue) selectedIsVisible = true
    })

    if (!selectedIsVisible) this.ticketSelectTarget.value = ""
  }

  setHours(event) {
    event.preventDefault()
    this.hoursTarget.value = event.currentTarget.dataset.hours
  }
}
