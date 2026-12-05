import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import process from 'node:process'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      '/api': {
        target: process.env.POPUTNO_API_URL || 'http://127.0.0.1:3001',
        changeOrigin: false,
      },
    },
  },
})
