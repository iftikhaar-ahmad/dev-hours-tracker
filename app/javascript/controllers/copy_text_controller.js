import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "label"]
  static values = { defaultLabel: String, successLabel: String }

  connect() {
    this.resetTimer = null
  }

  disconnect() {
    if (this.resetTimer) clearTimeout(this.resetTimer)
  }

  async copy() {
    const text = this.copySourceText()
    if (!text.trim()) return

    const copied = await this.copyWithClipboard(text)
    if (copied) this.showSuccessState()
  }

  async copyWithClipboard(text) {
    if (navigator.clipboard && window.isSecureContext) {
      try {
        await navigator.clipboard.writeText(text)
        return true
      } catch {
        return this.copyWithSelection(text)
      }
    }

    return this.copyWithSelection(text)
  }

  copyWithSelection(text) {
    const temp = document.createElement("textarea")
    temp.value = text
    temp.setAttribute("readonly", "")
    temp.style.position = "absolute"
    temp.style.left = "-9999px"
    document.body.appendChild(temp)
    temp.select()
    const copied = document.execCommand("copy")
    document.body.removeChild(temp)
    return copied
  }

  showSuccessState() {
    if (!this.hasLabelTarget) return

    this.labelTarget.textContent = this.successLabelValue || "Copied"
    if (this.resetTimer) clearTimeout(this.resetTimer)

    this.resetTimer = setTimeout(() => {
      this.labelTarget.textContent = this.defaultLabelValue || "Copy Draft"
    }, 1600)
  }

  copySourceText() {
    if (this.hasSourceTarget) {
      return this.sourceTarget.value || this.sourceTarget.textContent || ""
    }

    const draftMount = this.element.querySelector("[data-draft-mount]")
    return draftMount?.dataset?.draftText || ""
  }
}
