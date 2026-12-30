import { fileURLToPath, URL } from 'node:url'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// Builds into web/dist, which fxmanifest.lua serves directly
// ("ui_page web/dist/index.html"). File layout (js/app.js,
// js/chunk-vendors.js, css/app.css) matches what the original bundle shipped.
export default defineConfig({
  plugins: [vue()],
  base: './',
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url))
    }
  },
  build: {
    outDir: 'dist',
    emptyOutDir: true,
    assetsInlineLimit: 0,
    rollupOptions: {
      output: {
        entryFileNames: 'js/app.js',
        chunkFileNames: 'js/chunk-vendors.js',
        assetFileNames: (asset) => {
          const name = asset.names?.[0] ?? asset.name ?? ''
          if (name.endsWith('.css')) return 'css/app.css'
          if (/\.(ttf|otf|woff2?|eot)$/i.test(name)) return 'fonts/[name][extname]'
          return 'assets/[name][extname]'
        },
        manualChunks(id) {
          if (id.includes('node_modules')) return 'chunk-vendors'
        }
      }
    }
  },
  server: {
    port: 3000
  }
})
