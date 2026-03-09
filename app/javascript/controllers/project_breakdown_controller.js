import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "query",
    "tab",
    "visibleCount",
    "emptyState",
    "detail",
    "detailTitle",
    "detailHours",
    "detailEntries",
    "detailDays",
    "detailTickets",
    "detailTopTickets",
    "detailDraft"
  ]
  static values = { defaultId: Number }

  connect() {
    if (!this.hasTabTarget) return
    this.applyFilter()
    this.selectDefault()
  }

  filter() {
    this.applyFilter()
    this.ensureVisibleSelection()
    this.renderSelected()
  }

  select(event) {
    this.selectedId = Number(event.currentTarget.dataset.projectId)
    this.renderSelected()
  }

  applyFilter() {
    const query = this.hasQueryTarget ? this.queryTarget.value.trim().toLowerCase() : ""
    let visible = 0

    this.tabTargets.forEach((tab) => {
      const name = (tab.dataset.projectName || "").toLowerCase()
      const shouldShow = query.length === 0 || name.includes(query)
      tab.classList.toggle("hidden", !shouldShow)
      if (shouldShow) visible += 1
    })

    if (this.hasVisibleCountTarget) this.visibleCountTarget.textContent = `${visible}`
    if (this.hasEmptyStateTarget) this.emptyStateTarget.classList.toggle("hidden", visible > 0)
    if (this.hasDetailTarget) this.detailTarget.classList.toggle("hidden", visible === 0)
  }

  selectDefault() {
    if (!this.hasTabTarget) return

    const preferred = this.tabTargets.find((tab) => Number(tab.dataset.projectId) === this.defaultIdValue)
    this.selectedId = Number((preferred || this.tabTargets[0]).dataset.projectId)
    this.renderSelected()
  }

  ensureVisibleSelection() {
    const selectedTab = this.tabTargets.find((tab) => Number(tab.dataset.projectId) === this.selectedId)
    if (selectedTab && !selectedTab.classList.contains("hidden")) return

    const firstVisible = this.tabTargets.find((tab) => !tab.classList.contains("hidden"))
    this.selectedId = firstVisible ? Number(firstVisible.dataset.projectId) : null
  }

  renderSelected() {
    if (!this.selectedId) return

    const selectedTab = this.tabTargets.find((tab) => Number(tab.dataset.projectId) === this.selectedId)
    if (!selectedTab) return

    this.tabTargets.forEach((tab) => {
      const active = Number(tab.dataset.projectId) === this.selectedId
      tab.classList.toggle("bg-blue-50", active)
      tab.classList.toggle("border-blue-300", active)
      tab.classList.toggle("text-blue-700", active)
      tab.classList.toggle("bg-white", !active)
      tab.classList.toggle("border-slate-200", !active)
      tab.classList.toggle("text-slate-700", !active)
    })

    this.detailTitleTarget.textContent = selectedTab.dataset.projectName || ""
    this.detailTitleTarget.href = selectedTab.dataset.projectUrl || "#"
    this.detailHoursTarget.textContent = `${selectedTab.dataset.totalHours || 0}h`
    this.detailEntriesTarget.textContent = selectedTab.dataset.entriesCount || "0"
    this.detailDaysTarget.textContent = selectedTab.dataset.activeDaysCount || "0"
    this.detailTicketsTarget.textContent = selectedTab.dataset.ticketsCount || "0"

    const draft = selectedTab.dataset.draftText || ""
    this.detailDraftTarget.value = draft
    const rows = Math.min(Math.max(draft.split(/\r?\n/).length + 1, 8), 24)
    this.detailDraftTarget.rows = rows

    this.renderTopTickets(selectedTab.dataset.topTickets || "[]")
  }

  renderTopTickets(json) {
    let rows = []
    try {
      rows = JSON.parse(json)
    } catch {
      rows = []
    }

    this.detailTopTicketsTarget.innerHTML = ""

    if (!rows.length) {
      const empty = document.createElement("p")
      empty.className = "text-xs text-slate-500"
      empty.textContent = "No ticket activity."
      this.detailTopTicketsTarget.appendChild(empty)
      return
    }

    rows.slice(0, 5).forEach((row) => {
      const wrapper = document.createElement("div")
      wrapper.className = "rounded-lg border border-slate-200 bg-white px-2.5 py-2"

      const lineOne = document.createElement("div")
      lineOne.className = "flex items-center justify-between gap-2 text-xs"

      const ticket = document.createElement("p")
      ticket.className = "truncate font-semibold text-slate-900"
      ticket.textContent = row.ticket_number

      const hours = document.createElement("span")
      hours.className = "shrink-0 font-semibold text-slate-900"
      hours.textContent = `${row.hours}h`

      lineOne.append(ticket, hours)

      const lineTwo = document.createElement("p")
      lineTwo.className = "mt-0.5 truncate text-xs text-slate-500"
      lineTwo.textContent = row.ticket_title

      wrapper.append(lineOne, lineTwo)
      this.detailTopTicketsTarget.appendChild(wrapper)
    })
  }
}
