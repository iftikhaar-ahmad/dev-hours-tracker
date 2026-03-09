import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal", "title", "scheduledList", "deadlineList", "emptyState", "panel", "prevButton", "nextButton"]

  connect() {
    this.boundEscape = this.handleEscape.bind(this)
    window.addEventListener("keydown", this.boundEscape)
    this.closeTimer = null
  }

  disconnect() {
    window.removeEventListener("keydown", this.boundEscape)
    if (this.closeTimer) clearTimeout(this.closeTimer)
  }

  openFromLink(event) {
    event.preventDefault()
    if (this.shouldIgnore(event.target, event.currentTarget)) return

    const source = event.currentTarget
    this.openFromElement(source.closest(".calendar-day"), source.dataset)
  }

  openFromDay(event) {
    if (this.shouldIgnore(event.target, event.currentTarget)) return
    this.openFromElement(event.currentTarget, event.currentTarget.dataset)
  }

  openFromDayKeyboard(event) {
    if (!["Enter", " "].includes(event.key)) return
    event.preventDefault()
    this.openFromElement(event.currentTarget, event.currentTarget.dataset)
  }

  closeOnBackdrop(event) {
    if (this.hasPanelTarget && this.panelTarget.contains(event.target)) return
    this.close()
  }

  handleEscape(event) {
    if (event.key !== "Escape") return
    if (this.modalTarget.classList.contains("hidden")) return

    this.close()
  }

  openFromElement(sourceElement, dataset) {
    this.currentDayElement = sourceElement || null
    this.setSelectedDay(sourceElement)
    this.populateModal({
      dateLabel: dataset.dateLabel,
      scheduled: this.parseProjects(dataset.scheduled),
      deadlines: this.parseProjects(dataset.deadlines)
    })
    this.updateDayNavigation()
    this.showModal()
  }

  setSelectedDay(source) {
    this.element.querySelectorAll(".planner-day-selected").forEach((el) => {
      el.classList.remove("planner-day-selected")
      el.removeAttribute("aria-current")
    })

    if (!source) return
    source.classList.add("planner-day-selected")
    source.setAttribute("aria-current", "date")
  }

  populateModal({ dateLabel, scheduled = [], deadlines = [] }) {
    this.titleTarget.textContent = dateLabel || "Day details"
    this.renderList(this.scheduledListTarget, scheduled)
    this.renderList(this.deadlineListTarget, deadlines)

    const hasAnyDetails = scheduled.length > 0 || deadlines.length > 0
    this.emptyStateTarget.classList.toggle("hidden", hasAnyDetails)
  }

  showModal() {
    if (this.closeTimer) {
      clearTimeout(this.closeTimer)
      this.closeTimer = null
    }

    this.modalTarget.classList.remove("hidden")
    requestAnimationFrame(() => {
      this.modalTarget.classList.remove("opacity-0")
      this.panelTarget.classList.remove("opacity-0", "translate-y-2", "scale-[0.98]")
    })
    document.body.classList.add("overflow-hidden")
  }

  previousDay() {
    const days = this.navigableDays()
    if (!days.length || !this.currentDayElement) return

    const currentIndex = days.indexOf(this.currentDayElement)
    if (currentIndex <= 0) return

    const previous = days[currentIndex - 1]
    this.openFromElement(previous, previous.dataset)
  }

  nextDay() {
    const days = this.navigableDays()
    if (!days.length || !this.currentDayElement) return

    const currentIndex = days.indexOf(this.currentDayElement)
    if (currentIndex < 0 || currentIndex >= days.length - 1) return

    const next = days[currentIndex + 1]
    this.openFromElement(next, next.dataset)
  }

  renderList(container, projects) {
    container.innerHTML = ""

    if (!projects.length) {
      const empty = document.createElement("p")
      empty.className = "text-xs text-slate-500"
      empty.textContent = "No items for this section."
      container.appendChild(empty)
      return
    }

    projects.forEach((project) => {
      const link = document.createElement("a")
      link.href = `/projects/${project.id}`
      link.className = "calendar-entry"
      link.dataset.turboFrame = "_top"

      const dot = document.createElement("span")
      dot.className = "calendar-entry-dot"
      dot.style.backgroundColor = project.color || "#2563eb"

      const name = document.createElement("span")
      name.className = "calendar-entry-ticket"
      name.textContent = project.name

      link.append(dot, name)
      container.appendChild(link)
    })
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

  shouldIgnore(target, currentTarget) {
    const interactive = target.closest("a, button, input, select, textarea, form, label")
    return Boolean(interactive && interactive !== currentTarget)
  }

  close() {
    this.modalTarget.classList.add("opacity-0")
    this.panelTarget.classList.add("opacity-0", "translate-y-2", "scale-[0.98]")

    this.closeTimer = setTimeout(() => {
      this.modalTarget.classList.add("hidden")
      document.body.classList.remove("overflow-hidden")
      this.closeTimer = null
    }, 200)
  }

  updateDayNavigation() {
    if (!this.hasPrevButtonTarget || !this.hasNextButtonTarget) return

    const days = this.navigableDays()
    const currentIndex = this.currentDayElement ? days.indexOf(this.currentDayElement) : -1
    this.prevButtonTarget.disabled = currentIndex <= 0
    this.nextButtonTarget.disabled = currentIndex < 0 || currentIndex >= days.length - 1
  }

  navigableDays() {
    return Array.from(this.element.querySelectorAll(".calendar-day[data-date-label]"))
  }

}
