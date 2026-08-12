import React, { useState } from 'react'
import { killProcess, listProcesses } from '../api'

function ProcessItem({ p, onKilled }) {
  const [busy, setBusy] = useState(false)

  async function handleKill() {
    setBusy(true)
    await killProcess(p.pid)
    setBusy(false)
    onKilled()
  }

  // Determine icon based on process name
  let icon = '⚙'
  let color = 'blue'
  if (p.name?.includes('monerod')) { icon = '⛏'; color = 'green' }
  else if (p.name?.includes('wallet-rpc')) { icon = '🔗'; color = 'orange' }
  else if (p.name?.includes('wallet-cli')) { icon = '⌨'; color = 'yellow' }

  return (
    <div className="process-item">
      <div style={{ display: 'flex', alignItems: 'center', gap: 12, flex: 1, minWidth: 0 }}>
        <div className={`card-icon ${color}`} style={{ flexShrink: 0, width: 28, height: 28, fontSize: 13 }}>
          {icon}
        </div>
        <div className="process-info">
          <div className="process-name">{p.name}</div>
          <div className="process-pid">PID {p.pid} · {p.username || 'root'}</div>
          <div className="process-cmd" title={p.cmdline}>{p.cmdline}</div>
        </div>
      </div>
      <button
        className="btn btn-danger btn-sm"
        onClick={handleKill}
        disabled={busy}
      >
        {busy ? 'Stopping…' : 'Kill'}
      </button>
    </div>
  )
}

export default function Processes({ data, loading, onRefresh }) {
  const list = data?.processes || []

  return (
    <div className="card">
      <div className="card-header">
        <div className="card-title">
          <div className="card-icon red">⚡</div>
          Processes
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <span className="badge green">{list.length} active</span>
          <button className="btn btn-sm" onClick={onRefresh} disabled={loading}>
            ↻
          </button>
        </div>
      </div>
      {loading && !data ? (
        <div className="loading-bar" />
      ) : list.length === 0 ? (
        <div style={{ textAlign: 'center', padding: '32px 0', color: 'var(--text-muted)' }}>
          No Monero processes running
        </div>
      ) : (
        <div className="process-list">
          {list.map(p => (
            <ProcessItem key={p.pid} p={p} onKilled={onRefresh} />
          ))}
        </div>
      )}
    </div>
  )
}
