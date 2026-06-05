import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["bodyFields", "methodSelect"]

  connect() {
    this.toggleBodyFields()
  }

  toggleBodyFields() {
    const method = this.methodSelectTarget.value
    const showBody = ["POST", "PUT", "PATCH"].includes(method)
    this.bodyFieldsTarget.classList.toggle("hidden", !showBody)
  }
}
