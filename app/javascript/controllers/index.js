// app/javascript/controllers/index.js
import { Application } from "@hotwired/stimulus"

const application = Application.start()

// Automatically load all controllers from this directory
const context = require.context(".", true, /\.js$/)
context.keys().forEach((key) => {
  const controller = context(key)
  const controllerName = key.replace("./", "").replace(".js", "")
  application.register(controllerName, controller.default)
})
