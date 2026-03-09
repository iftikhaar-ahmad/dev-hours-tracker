import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "project",
    "workType",
    "scheduleSelect",
    "scheduleOption",
    "scheduledSection",
    "closedScopeSection",
    "startDate",
    "deadline"
  ]

  connect() {
    this.sync()
  }

  sync() {
    const scheduledWeek = this.workTypeTarget.value === "scheduled_week"

    this.scheduledSectionTarget.classList.toggle("hidden", !scheduledWeek)
    this.closedScopeSectionTarget.classList.toggle("hidden", scheduledWeek)
    this.scheduleSelectTarget.disabled = !scheduledWeek

    this.startDateTarget.disabled = scheduledWeek
    this.deadlineTarget.disabled = scheduledWeek

    this.filterScheduleOptions()
  }

  filterScheduleOptions() {
    const projectId = this.projectTarget.value
    const selectedOption = this.scheduleSelectTarget.selectedOptions[0]
    let selectedStillVisible = false

    this.scheduleOptionTargets.forEach((option) => {
      const optionProjectId = option.dataset.projectId
      const visible = option.value === "" || optionProjectId === projectId
      option.hidden = !visible

      if (selectedOption && option.value === selectedOption.value && visible) {
        selectedStillVisible = true
      }
    })

    if (!selectedStillVisible) this.scheduleSelectTarget.value = ""
  }
}
