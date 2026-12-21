import { Controller } from '@hotwired/stimulus'

// The marker is 16px wide and high, and drawn centred on the point
const MARKER_OFFSET = 8

export default class extends Controller {
  static targets = [
    'hiddenIdInput', 
    'hiddenUrlInput', 
    'hiddenFilenameInput',
    'hiddenWidthInput', 
    'hiddenHeightInput', 
    'hiddenByteSizeInput',
    'hiddenAltTextInput',
    'hiddenFocalXInput',
    'hiddenFocalYInput',
    'focalPointMarker',
    'image'
  ]
  static values = {
    searchPath: String,
    spreadFields: Boolean
  }

  connect() {
    if (!this.hasFocalPointMarkerTarget) return

    // The setting's panel can be drawn hidden, so the marker is placed again whenever the image takes a size
    this.resizeObserver = new ResizeObserver(() => this.placeFocalPointMarker())
    this.resizeObserver.observe(this.imageTarget)
  }

  disconnect() {
    this.resizeObserver?.disconnect()
  }

  focus() {
    this.openPicker()
  }

  openPicker() {
    const frame = document.querySelector('turbo-frame[id="modal"]')
    frame.src = this.searchPathValue
  }

  onImageSelected(event) {
    const { image } = event.detail

    for (const [key, target] of Object.entries(this.hiddenInputMaps())) {
      target.value = image[key]
    }      
    this.resetFocalPoint()
    
    this.imageTarget.classList.remove('hidden')
    this.imageTarget.src = image.url
    this.element.classList.remove('none')

    this.dispatch('change', { detail: { value: image }})
  }

  onChangeAltText() {
    this.dispatch('change', { detail: { value: this.currentValue() }})
  }

  setFocalPoint(event) {
    const box = this.renderedImageBox()
    if (!box) return

    this.hiddenFocalXInputTarget.value = this.percentage(event.clientX - box.left, box.width)
    this.hiddenFocalYInputTarget.value = this.percentage(event.clientY - box.top, box.height)
    this.placeFocalPointMarker()

    this.dispatch('change', { detail: { value: this.currentValue() }})
  }

  placeFocalPointMarker() {
    if (!this.hasFocalPointMarkerTarget) return

    const box = this.renderedImageBox()
    const marker = this.focalPointMarkerTarget
    if (!box) return marker.classList.add('hidden')

    // The preview's box, which the marker is positioned in; a hidden marker has no offsetParent to ask
    const container = marker.parentElement.getBoundingClientRect()
    const x = parseFloat(this.hiddenFocalXInputTarget.value || 50)
    const y = parseFloat(this.hiddenFocalYInputTarget.value || 50)
    marker.style.left = `${box.left - container.left + box.width * x / 100 - MARKER_OFFSET}px`
    marker.style.top = `${box.top - container.top + box.height * y / 100 - MARKER_OFFSET}px`
    marker.classList.remove('hidden')
  }

  clear() {
    Object.values(this.hiddenInputMaps()).forEach(target => target.value = '')
    this.resetFocalPoint()

    if (this.hasHiddenAltTextInputTarget) {
      this.hiddenAltTextInputTarget.value = ''
    }

    this.element.classList.add('none')
    const value = this.spreadFieldsValue ? {} : null
    this.dispatch('change', { detail: { value }})
  }

  currentValue() {
    const value = {}
    for (const [key, target] of Object.entries(this.hiddenInputMaps())) {
      value[key] = target.value
    }
    if (this.hasHiddenAltTextInputTarget) value.alt_text = this.hiddenAltTextInputTarget.value
    if (this.hasHiddenFocalXInputTarget) {
      value.focal_x = this.hiddenFocalXInputTarget.value
      value.focal_y = this.hiddenFocalYInputTarget.value
    }
    return value
  }

  resetFocalPoint() {
    if (!this.hasHiddenFocalXInputTarget) return

    this.hiddenFocalXInputTarget.value = ''
    this.hiddenFocalYInputTarget.value = ''
    this.placeFocalPointMarker()
  }

  // The image is drawn whole inside its box (object-contain), so the box can show the checkerboard beside or above it
  renderedImageBox() {
    const image = this.imageTarget
    const rect = image.getBoundingClientRect()
    if (!image.naturalWidth || !rect.width || !rect.height) return null

    const scale = Math.min(rect.width / image.naturalWidth, rect.height / image.naturalHeight)
    const width = image.naturalWidth * scale
    const height = image.naturalHeight * scale
    return {
      left: rect.left + (rect.width - width) / 2,
      top: rect.top + (rect.height - height) / 2,
      width,
      height
    }
  }

  percentage(offset, length) {
    return Math.min(100, Math.max(0, Math.round(offset / length * 100)))
  }

  hiddenInputMaps() {
    if (!this.spreadFieldsValue) return { url: this.hiddenUrlInputTarget }

    return {
      id: this.hiddenIdInputTarget, 
      url: this.hiddenUrlInputTarget, 
      filename: this.hiddenFilenameInputTarget,
      width: this.hiddenWidthInputTarget, 
      height: this.hiddenHeightInputTarget,
      byte_size: this.hiddenByteSizeInputTarget
    }
  }
}
