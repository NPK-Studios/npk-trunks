<template>
  <div class="keys-ui">
    <div class="pill">
      <div v-for="(part, partIndex) in keys" :key="partIndex" class="part key-type">
        <div class="keys">
          <div v-for="(key, keyIndex) in part.keys" :key="keyIndex" class="key">
            {{ key }}
          </div>
        </div>
        <p class="function">{{ part.label }}</p>
      </div>
    </div>
  </div>
</template>

<script>
import { mapState } from 'vuex'

export default {
  name: 'Keys',
  computed: {
    ...mapState('os', ['keys'])
  }
}
</script>

<style scoped>
.keys-ui {
  position: absolute;
  bottom: 2rem;
  right: 2rem;
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 1.5rem;
  color: #fff;
  font-family: 'DM Sans', sans-serif;
}

.pill {
  display: flex;
  gap: 1.5rem;
  padding: 0.75rem 1.5rem;
  background: rgba(8, 11, 17, 0.85);
  border-radius: 1rem;
}

.pill .part {
  display: flex;
  flex-direction: column;
  gap: 0.3125rem;
  min-width: 6rem;
}

.pill .part.key-type {
  flex-direction: row;
  align-items: center;
  gap: 1rem;
}

.pill .part:not(:last-child) {
  padding-right: 1.5rem;
  border-right: 1px solid #1c222c;
}

.pill .part .dark {
  color: rgba(255, 255, 255, 0.5);
  font-size: 0.875rem;
}

.pill .part .function {
  font-size: 0.875rem;
  font-weight: 700;
}

.pill .part .big {
  color: #fff;
  font-size: 2rem;
  font-weight: 700;
}

.pill .part .keys {
  display: flex;
  gap: 0.5rem;
  isolation: isolate;
}

.pill .part .keys .key {
  position: relative;
  display: flex;
  justify-content: center;
  align-items: center;
  min-width: 2rem;
  height: 2rem;
  padding-left: 0.5rem;
  padding-right: 0.5rem;
  font-size: 0.875rem;
  font-weight: 700;
  background: linear-gradient(0deg, #080b11, #080b11), rgba(255, 255, 255, 0.08);
}

.pill .part .keys .key::before {
  content: ' ';
  z-index: -1;
  position: absolute;
  top: -1px;
  left: -1px;
  width: calc(100% + 2px);
  height: calc(100% + 2px);
  background: linear-gradient(180deg, rgba(24, 155, 243, 0.3), rgba(24, 155, 243, 0));
  border-radius: inherit;
}
</style>
