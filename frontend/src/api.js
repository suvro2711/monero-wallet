const BASE = import.meta.env.VITE_API_URL || 'http://localhost:8000'

async function api(path, opts) {
  const res = await fetch(BASE + path, opts)
  const text = await res.text()
  try { return JSON.parse(text) } catch { return { status: res.status, text } }
}

export const getBalance   = () => api('/wallet/balance')
export const getAddress   = () => api('/wallet/address')
export const getAddresses = () => api('/wallet/addresses')
export const getHeight    = () => api('/wallet/height')
export const getTransfers = () => api('/wallet/transfers')
export const callRpc      = (method, params) => api('/wallet/rpc', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ method, params })
})
export const listProcesses = () => api('/processes')
export const killProcess   = (pid) => api(`/processes/kill/${pid}`, { method: 'POST' })
