import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["select", "row", "separator", "empty"]

  connect() {
    this.filter()
  }

  filter() {
    if (!this.hasSelectTarget) return

    const selectedMonth = this.selectTarget.value
    const visibleMonths = new Set()
    let visibleRows = 0

    this.rowTargets.forEach((row) => {
      const rowMonth = row.dataset.monthKey
      const visible = selectedMonth === "all" || rowMonth === selectedMonth
      row.classList.toggle("hidden", !visible)

      if (visible) {
        visibleRows += 1
        visibleMonths.add(rowMonth)
      }
    })

    this.separatorTargets.forEach((separator) => {
      const separatorMonth = separator.dataset.monthKey
      const visible = visibleMonths.has(separatorMonth)
      separator.classList.toggle("hidden", !visible)
    })

    if (this.hasEmptyTarget) {
      this.emptyTarget.classList.toggle("hidden", visibleRows > 0)
    }
  }
}
