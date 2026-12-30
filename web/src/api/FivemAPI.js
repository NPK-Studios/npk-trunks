import store from '../store'

// Resource name the NUI callbacks are POSTed to. GetParentResourceName() is
// injected by the CfxRE NUI runtime and returns the resource that owns the
// ui_page, so renaming the folder keeps working. The fallback only matters
// when running `npm run dev` in a normal browser.
const RESOURCE_NAME =
  typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'npk-trunks'

const RESOURCE_URL = `https://${RESOURCE_NAME}/`

class FivemAPI {
  constructor() {
    this.log = store.state.isDev

    window.addEventListener('message', (message) => {
      const event = message.data.event
      if (event === undefined) return

      const handler = this[`on_${event}`]
      if (typeof handler !== 'function') return

      handler.call(this, message.data)
    })
  }

  async postInternal(url, endpoint, data, parseJson = false) {
    const body = data === undefined ? '{}' : JSON.stringify(data)
    const response = await fetch(url + endpoint, { body, method: 'POST' })

    return parseJson ? await response.json() : await response.text()
  }

  async post(endpoint, data, parseJson = false) {
    return this.postInternal(RESOURCE_URL, endpoint, data, parseJson)
  }

  async postForResource(resource, endpoint, data, parseJson = false) {
    return this.postInternal(`https://${resource}/`, endpoint, data, parseJson)
  }

  // { event: "sendAppEvent", app, action, payload } -> store.dispatch("app/action")
  async on_sendAppEvent({ app, action, payload }) {
    if (this.log) console.log('[FivemAPI] sendAppEvent', app, action, payload)

    await store.dispatch(`${app}/${action}`, payload)
  }
}

export default new FivemAPI()
