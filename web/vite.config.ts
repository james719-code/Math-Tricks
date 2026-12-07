/// <reference types="vitest/config" />
import path from 'node:path'
import tailwindcss from '@tailwindcss/vite'
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

export default defineConfig({
  plugins: [react(), tailwindcss()],
  resolve: {
    alias: { '@': path.resolve(import.meta.dirname, './src') },
  },
  build: {
    // motion + radix make up most of the main chunk (~177 kB gzipped); that is fine for a landing page.
    chunkSizeWarningLimit: 600,
  },
  test: {
    environment: 'node',
  },
})
