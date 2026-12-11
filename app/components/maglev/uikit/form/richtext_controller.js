import { Controller } from '@hotwired/stimulus'
import { Editor, Document, Text, Paragraph, Heading, Blockquote, CodeBlock, History, Bold, Italic, Underline, Strike, Superscript, HardBreak, Link, ListItem, BulletList, OrderedList, Table, TableRow, TableHeader, TableCell } from 'tiptap'
import { log } from 'maglev-controllers/utils'

const MaglevLink = Link.extend({
  addAttributes() {
    return {
      href: {
        default: null,
        parseHTML(element) {
          return element.getAttribute('href')
        },
      },
      target: {
        default: this.options.HTMLAttributes.target,
      },
      rel: {
        default: this.options.HTMLAttributes.rel,
      },
      class: {
        default: this.options.HTMLAttributes.class,
      },
      'maglev-link-type': {
        default: 'url'
      },
      'maglev-link-id': {
        default: null,
      },
      'maglev-section-id': {
        default: null,
      },
    }
  },
})

export default class extends Controller {
  static targets = ['editor', 'hiddenInput', 'button', 'blockButton', 'tableButton']
  static values = { inputName: String, content: String, lineBreak: Boolean, tables: Boolean, formats: Array, editLinkPath: String }

  connect() {
    this.buildEditor()
  }

  buildEditor() {
    this.editor = new Editor({
      element: this.editorTarget,
      extensions: this.buildExtensions(),
      content: this.contentValue,
      onSelectionUpdate: ({ editor }) => {
        // Simple actions
        this.toggleButtonState('bold', editor.isActive('bold'))        
        this.toggleButtonState('italic', editor.isActive('italic'))
        this.toggleButtonState('underline', editor.isActive('underline'))
        this.toggleButtonState('strikethrough', editor.isActive('strikethrough'))
        this.toggleButtonState('superscript', editor.isActive('superscript'))
        this.toggleButtonState('unordered_list', editor.isActive('bulletList'))
        this.toggleButtonState('ordered_list', editor.isActive('orderedList'))
        this.toggleButtonState('link', editor.isActive('link'))

        // Block buttons
        this.toggleBlockButtonState()
        this.toggleTableButtonState()
      },
      onUpdate: ({ editor }) => {
        const content = this.getHTML(editor)
        this.hiddenInputTarget.value = content
        this.dispatch('change', { detail: { value:content } })
      }
    })
    this.toggleBlockButtonState()
    this.toggleTableButtonState()
  }

  disconnect() {
    this.editor?.destroy()
    this.editor = null
  }

  // Only the formats the setting offers are in the editor, so what is pasted into it loses the others too
  buildExtensions() {
    const marks = {
      bold: Bold,
      italic: Italic,
      underline: Underline,
      strikethrough: Strike,
      superscript: Superscript,
      link: MaglevLink.configure({ openOnClick: false, target: null }),
    }
    const extensions = [
      Document, Text, Paragraph, History,
      ...Object.entries(marks).filter(([name]) => this.offers(name)).map(([, mark]) => mark),
    ]
    // Line break (ie: <br> instead of <p>)
    if (this.lineBreakValue) {
      const customHardBreak = HardBreak.extend({
        addKeyboardShortcuts () {
          return {
            Enter: () => this.editor.commands.setHardBreak()
          }
        }
      })
      extensions.push(customHardBreak)
    } else {
      extensions.push(...this.blockExtensions())
      if (this.tablesValue) {
        extensions.push(Table.configure({ resizable: false }), TableRow, TableHeader, TableCell)
      }
    }
    return extensions
  }

  blockExtensions() {
    const extensions = []
    if (this.offers('blockquote')) extensions.push(Blockquote)
    if (this.offers('code_block')) extensions.push(CodeBlock)
    if (this.offers('unordered_list') || this.offers('ordered_list')) extensions.push(ListItem)
    if (this.offers('unordered_list')) extensions.push(BulletList)
    if (this.offers('ordered_list')) extensions.push(OrderedList)
    const levels = [2, 3, 4].filter(level => this.offers(`heading_${level}`))
    if (levels.length) extensions.push(Heading.configure({ levels }))
    return extensions
  }

  offers(format) {
    return this.formatsValue.includes(format)
  }

  getHTML(editor) {
    const content = editor.getHTML()
    return this.lineBreakValue ? content.replace(/<\/?p>/g, '') : content      
  }

  focus() {
    this.editor.commands.focus('end')
  }

  // Mark buttons

  toggleBold(event) {
    this.editor.chain().focus().toggleBold().run()
    event.currentTarget.classList.toggle('active')
  }

  toggleItalic(event) {
    this.editor.chain().focus().toggleItalic().run()
    event.currentTarget.classList.toggle('active')
  }

  toggleUnderline(event) {
    this.editor.chain().focus().toggleUnderline().run()
    event.currentTarget.classList.toggle('active')
  }

  toggleStrikethrough(event) {
    this.editor.chain().focus().toggleStrike().run()
    event.currentTarget.classList.toggle('active')
  }

  toggleSuperscript(event) {
    this.editor.chain().focus().toggleSuperscript().run()
    event.currentTarget.classList.toggle('active')
  }

  toggleUnorderedList(event) {
    this.editor.commands.toggleBulletList()
    event.currentTarget.classList.toggle('active', this.editor.isActive('bulletList'))
    this.toggleButtonState('ordered_list', false)
  }

  toggleOrderedList(event) {
    this.editor.chain().focus().toggleOrderedList().run()
    event.currentTarget.classList.toggle('active', this.editor.isActive('orderedList'))
    this.toggleButtonState('unordered_list', false)
  }

  toggleParagraph() {
    this.editor.commands.setParagraph()
    this.toggleBlockButtonState()
  }

  toggleHeading2() {
    this.editor.commands.toggleHeading({ level: 2 })
    this.toggleBlockButtonState()
  }

  toggleHeading3() {
    this.editor.commands.toggleHeading({ level: 3 })
    this.toggleBlockButtonState()
  }

  toggleHeading4() {
    this.editor.commands.toggleHeading({ level: 4 })
    this.toggleBlockButtonState()
  }

  toggleBlockquote() {
    this.editor.commands.toggleBlockquote()
    this.toggleBlockButtonState()
  }

  toggleCodeBlock() {
    this.editor.commands.toggleCodeBlock()
    this.toggleBlockButtonState()
  }

  // Table buttons

  insertTable() {
    this.editor.chain().focus().insertTable({ rows: 3, cols: 3, withHeaderRow: true }).run()
  }

  addRowAfter() {
    this.editor.chain().focus().addRowAfter().run()
  }

  addColumnAfter() {
    this.editor.chain().focus().addColumnAfter().run()
  }

  deleteRow() {
    this.editor.chain().focus().deleteRow().run()
  }

  deleteColumn() {
    this.editor.chain().focus().deleteColumn().run()
  }

  deleteTable() {
    this.editor.chain().focus().deleteTable().run()
  }

  // A table can't be inserted within another, and the other table buttons act on the table the cursor is in
  toggleTableButtonState() {
    if (!this.tablesValue) return

    const inTable = this.editor.isActive('table')
    this.buttonTargets.forEach(button => {
      if (button.dataset.name === 'table') button.classList.toggle('hidden', inTable)
    })
    this.tableButtonTargets.forEach(button => button.classList.toggle('hidden', !inTable))
  }

  toggleButtonState(name, isActive) {
    this.buttonTargets.forEach(button => {
      if (button.dataset.name !== name) return
      button.classList.toggle('active', isActive)
    })
  }

  toggleBlockButtonState() {
    if (!this.hasBlockButtonTarget) return

    let name = 'paragraph'
    if (this.editor.isActive('paragraph')) {
      name = 'paragraph'
    } else if (this.editor.isActive('heading', { level: 2 })) {
      name = 'heading_2'
    } else if (this.editor.isActive('heading', { level: 3 })) {
      name = 'heading_3'
    } else if (this.editor.isActive('heading', { level: 4 })) {
      name = 'heading_4'
    } else if (this.editor.isActive('blockquote')) {
      name = 'blockquote'
    } else if (this.editor.isActive('codeBlock')) {
      name = 'code_block'
    }
    this.blockButtonTarget.querySelectorAll(`[data-block-button-name]`).forEach(button => {
      button.classList.toggle('hidden', button.dataset.blockButtonName !== name)
    })
  }

  openLinkModal(event) {
    log('toggleLink', event)
    const url = new URL(this.editLinkPathValue, window.location.origin)
    const link = this.editor.getAttributes('link')

    log('toggleLink,build link from', link)
    
    url.searchParams.set('input_name', this.inputNameValue)
    url.searchParams.set('link[href]', link.href ?? '')
    url.searchParams.set('link[link_id]', link['maglev-link-id'])
    url.searchParams.set('link[section_id]', link['maglev-section-id'])
    url.searchParams.set('link[open_new_window]', link.target === '_blank')

    // get or guess the link type
    let linkType = link['maglev-link-type']
    if (!linkType) linkType = link.href?.startsWith('mailto:') ? 'email' : 'url'
    url.searchParams.set('link[link_type]', linkType)
    
    // email
    if (linkType === 'email')
      url.searchParams.set('link[email]', link.href.replace('mailto:', ''))
    
    Turbo.visit(url, { frame: 'modal' })
  }

  setLink(event) {
    const link = typeof event.detail === 'string' ? JSON.parse(event.detail) : event.detail
    log('setLink, link=', link)
    this.editor.commands.setLink({ 
      href: link.href, 
      target: link.open_new_window ? '_blank' : '', 
      'maglev-link-type': link.link_type,
      'maglev-link-id': link.link_id,
      'maglev-section-id': link.section_id
    })
  }

  unsetLink() {
    this.editor.commands.unsetLink()
    this.toggleButtonState('link', false)
  }
}