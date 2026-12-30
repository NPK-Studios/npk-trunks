// Namespaced "os" module.
//
// The Lua side talks to it through SendNUIAppAction(action, payload)
// (client/main.lua), which posts { event: "sendAppEvent", app: "os", action,
// payload }. FivemAPI dispatches that as `os/<action>`, so every action name
// below is part of the public contract with the resource:
//
//   SendNUIAppAction("setKeysVisible", true)
//   SendNUIAppAction("setKeys", { { keys = { "W", "S" }, label = "Position" } })

const state = {
  keysVisible: false,
  keys: [{ keys: ['ESC'], label: 'Test' }]
}

const getters = {}

const actions = {
  setKeysVisible({ commit }, payload) {
    commit('SET_KEYS_VISIBLE', payload)
  },
  setKeys({ commit }, payload) {
    commit('SET_KEYS', payload)
  }
}

const mutations = {
  SET_KEYS_VISIBLE(state, payload) {
    state.keysVisible = payload
  },
  SET_KEYS(state, payload) {
    state.keys = payload
  }
}

export default {
  namespaced: true,
  state,
  getters,
  actions,
  mutations
}
