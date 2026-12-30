import { createStore } from 'vuex'

import os from './modules/os'

export default createStore({
  state: {
    isDev: false
  },
  modules: {
    os
  }
})
