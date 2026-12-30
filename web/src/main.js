import { createApp } from 'vue'

import App from './App.vue'
import store from './store'
import FivemAPI from './api/FivemAPI'
import './assets/styles/global.css'

const app = createApp(App).use(store)

app.config.globalProperties.FivemAPI = FivemAPI
app.config.globalProperties.$store = store

app.mount('#app')
