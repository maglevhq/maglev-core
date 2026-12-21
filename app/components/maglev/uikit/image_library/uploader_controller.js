import { Controller } from '@hotwired/stimulus'
import { FetchRequest } from '@rails/request.js'
import { log } from 'maglev-controllers/utils'

export default class extends Controller {
  static targets = ['button', 'fileInput']
  static values = {
    createPath: String,
    refreshPath: String,
    maxsize: Number,
    accept: String,
    tooBigErrorMessage: String,
    wrongTypeErrorMessage: String,
  }

  connect() {
    log('UploaderController connected')
  }

  openFileDialog() {    
    this.fileInputTarget.click()
  }

  onFilesSelected() {    
    const files = Array.from(this.fileInputTarget.files)
    if (!files.every((file) => this.acceptedType(file))) {
      alert(this.wrongTypeErrorMessageValue)
      return
    }

    const allowedFiles = this.allowedFiles()
    if (allowedFiles) {
      this.buttonTarget.disabled = true
      this.uploadFiles(allowedFiles).then(() => {
         this.reloadFrameTag()
      })
      .catch((error) => {        
        console.error(error)
        alert('Network/Server connection error')
      }).finally(() => {
        this.buttonTarget.disabled = false
      })
    } else {
      alert(this.tooBigErrorMessageValue)
    }
  }

  uploadFiles(allowedFiles) {
    return Promise.all(allowedFiles.map((file) => this.uploadSingleFile({ file }, allowedFiles.length)))
  }

  uploadSingleFile(attributes, numberOfAssets) {
    const formData = new FormData()
    formData.append('number_of_assets', numberOfAssets)
    Object.entries(attributes).forEach(([key, value]) =>
      formData.append(`asset[${key}]`, value)
    )

    const request = new FetchRequest('post', this.createPathValue, { body: formData })
    return request.perform()
  }

  allowedFiles() {
    const allowedFiles = []
    const files = this.fileInputTarget.files
    for (var i = 0; i < files.length; i++) {
      const file = files[i]
      // No limit is given as 0
      if (file && (!this.maxsizeValue || file.size <= this.maxsizeValue)) {
        allowedFiles.push(file)
      } else return false
    }
    return allowedFiles
  }

  // The file dialog's filter can be switched off, so a file it should have hidden can still be chosen
  acceptedType(file) {
    return this.acceptValue.split(',').some((type) =>
      type.endsWith('/*') ? file.type.startsWith(type.slice(0, -1)) : file.type === type
    )
  }

  reloadFrameTag() {
    log('reloadFrameTag', this.refreshPathValue)
    const frame = document.querySelector(`turbo-frame#modal-dialog`)
    if (frame) {
      frame.src = this.refreshPathValue
      frame.reload()
    }
  }
}