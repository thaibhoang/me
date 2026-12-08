import { Controller } from "@hotwired/stimulus"

// Lights up each step of the hero terminal trace once, in order.
// With reduced motion every step is shown as done immediately.
export default class extends Controller {
  static targets = ["step", "status"]
  static values = { interval: { type: Number, default: 520 } }

  connect() {
    this.timers = []
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches

    if (reduceMotion) {
      this.stepTargets.forEach((step) => this.complete(step))
      this.finish()
      return
    }

    this.stepTargets.forEach((step, index) => {
      this.timers.push(setTimeout(() => this.complete(step), (index + 1) * this.intervalValue))
    })
    this.timers.push(setTimeout(() => this.finish(), (this.stepTargets.length + 1) * this.intervalValue))
  }

  disconnect() {
    this.timers.forEach(clearTimeout)
  }

  complete(step) {
    step.classList.add("is-done")
    const mark = step.querySelector("[data-mark]")
    if (mark) mark.textContent = "✓"
  }

  finish() {
    if (this.hasStatusTarget) this.statusTarget.textContent = this.statusTarget.dataset.doneText
  }
}
