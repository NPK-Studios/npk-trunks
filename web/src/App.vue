<template>
  <Keys v-if="keysVisible" />
</template>

<script>
import { mapState } from 'vuex'
import Keys from './components/Keys.vue'

export default {
  name: 'App',
  components: { Keys },
  computed: {
    ...mapState('os', ['keysVisible'])
  }
}
</script>
