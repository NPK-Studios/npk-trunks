<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import Keys from './components/Keys.vue'
import type { KeyGroup, NuiMessage } from './types'

const visible = ref(false)
const groups = ref<KeyGroup[]>([])

const onMessage = ({ data }: MessageEvent<NuiMessage>) => {
  if (data.event !== 'sendAppEvent' || data.app !== 'os') return
  if (data.action === 'setKeysVisible') visible.value = data.payload
  else if (data.action === 'setKeys') groups.value = data.payload
}

onMounted(() => window.addEventListener('message', onMessage))
onBeforeUnmount(() => window.removeEventListener('message', onMessage))
</script>

<template>
  <Keys v-if="visible" :groups="groups" />
</template>
