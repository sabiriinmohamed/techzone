import path from 'node:path'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { config, root } from './server/config.js'
import { securityHeaders as headers } from './server/lib/headers.js'

// The browser talks to one address. Requests for /api and /uploads are passed on to the Express server.
const target = { target: `http://127.0.0.1:${config.port}`, changeOrigin: false }
const serverFolder = path.join(root, 'server')
const isPrivate = (file) => `${path.resolve(file)}${path.sep}`.toLowerCase().startsWith(`${serverFolder}${path.sep}`.toLowerCase())

const proxy = { '/api': target, '/uploads': target }

// Vite can serve any file of the project. The server folder holds the database, so nothing in it may be sent to a browser.
const protectServerFolder = {
  name: 'protect-server-folder',
  configureServer(server) {
    server.middlewares.use((req, res, next) => {
      let blocked = true
      try {
        const address = decodeURIComponent(req.url.split(/[?#]/)[0])
        blocked = isPrivate(address.startsWith('/@fs/') ? address.slice(5) : path.join(root, address))
      } catch { /* an address that cannot be read is refused */ }
      if (!blocked) return next()
      res.statusCode = 404
      res.end('Not found')
    })
  },
}

export default defineConfig({
  plugins: [react(), tailwindcss(), protectServerFolder],
  // The API's own files never belong in the page, and database writes must not reload it.
  server: { port: Number(process.env.WEB_PORT) || 5173, headers, proxy, watch: { ignored: isPrivate } },
  preview: { headers, proxy },
})
