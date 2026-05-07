import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    watch: {
      usePolling: true, // This is the critical fix
    },
    host: true, // Listen on all network interfaces
    strictPort: true,
    port: 5173,
  }
})
