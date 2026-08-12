import React, { useState, useEffect, useCallback } from 'react'
import Balance from './components/Balance'
import Address from './components/Address'
import Transactions from './components/Transactions'
import RpcForm from './components/RpcForm'
import Processes from './components/Processes'
import { getBalance, getAddress, getHeight, getTransfers, listProcesses } from './api'

const REFRESH_INTERVAL = 30 // seconds

function formatXMR(atomic) {
  if (atomic == null) return '—'
  return (atomic / 1e12).toFixed(4)
}

export default function App() {
  const [data, setData] = useState({
    balance: null, address: null, height: null,
    transfers: null, processes: null
  })
  const [loading, setLoading] = useState(true)
  const [online, setOnline] = useState(true)
  const [countdown, setCountdown] = useState(REFRESH_INTERVAL)
  const [lastRefresh, setLastRefresh] = useState(null)

  const fetchAll = useCallback(async () => {
    try {
      const [bal, addr, ht, tx, proc] = await Promise.allSettled([
        getBalance(), getAddress(), getHeight(), getTransfers(), listProcesses()
      ])
      setData({
        balance: bal.status === 'fulfilled' ? bal.value : null,
        address: addr.status === 'fulfilled' ? addr.value : null,
        height: ht.status === 'fulfilled' ? ht.value : null,
        transfers: tx.status === 'fulfilled' ? tx.value : null,
        processes: proc.status === 'fulfilled' ? proc.value : null,
      })
      setOnline(bal.status === 'fulfilled' && !bal.value?.error)
      setLastRefresh(new Date())
    } catch {
      setOnline(false)
    } finally {
      setLoading(false)
      setCountdown(REFRESH_INTERVAL)
    }
  }, [])

  useEffect(() => { fetchAll() }, [fetchAll])

  useEffect(() => {
    const timer = setInterval(() => {
      setCountdown(c => {
        if (c <= 1) { fetchAll(); return REFRESH_INTERVAL }
        return c - 1
      })
    }, 1000)
    return () => clearInterval(timer)
  }, [fetchAll])

  const bal = data.balance?.result
  const unlocked = bal ? formatXMR(bal.unlocked_balance) : '—'
  const total = bal ? formatXMR(bal.balance) : '—'
  const locked = bal ? formatXMR(bal.balance - bal.unlocked_balance) : '0'
  const height = data.height?.result?.height ?? '—'

  // Count transactions
  const txResult = data.transfers?.result || {}
  const txIn = txResult.in || []
  const txOut = txResult.out || []
  const txPending = txResult.pending || []
  const txCount = txIn.length + txOut.length + txPending.length

  // Process count
  const procList = data.processes?.processes || []

  return (
    <div className="dashboard">
      {/* ── Header ──────────────────────────────── */}
      <header className="header">
        <div className="header-left">
          <div className="logo-icon">M</div>
          <h1>Monero <span>Wallet</span></h1>
        </div>
        <div className="header-status">
          <span className="auto-refresh">
            Refresh in {countdown}s
          </span>
          <button className="btn btn-sm" onClick={fetchAll} disabled={loading}>
            {loading ? <span className="loading-spinner" /> : '↻'} Refresh
          </button>
          <div className={`status-dot ${online ? '' : 'offline'}`}>
            {online ? 'Connected' : 'Offline'}
          </div>
        </div>
      </header>

      {/* ── Top Stat Cards ──────────────────────── */}
      <div className="grid-top">
        <div className="card">
          <div className="card-header">
            <div className="card-title">
              <div className="card-icon orange">◈</div>
              Unlocked Balance
            </div>
          </div>
          <div className="stat-value">{unlocked}</div>
          <div className="stat-sub">XMR</div>
          {loading && <div className="loading-bar" />}
        </div>

        <div className="card">
          <div className="card-header">
            <div className="card-title">
              <div className="card-icon blue">◇</div>
              Total Balance
            </div>
          </div>
          <div className="stat-value">{total}</div>
          <div className="stat-sub">XMR</div>
          {locked !== '0' && locked !== '0.0000' && (
            <div className="stat-label">
              <span className="badge yellow">{locked} XMR locked</span>
            </div>
          )}
        </div>

        <div className="card">
          <div className="card-header">
            <div className="card-title">
              <div className="card-icon green">⧉</div>
              Blockchain Height
            </div>
          </div>
          <div className="stat-value">{typeof height === 'number' ? height.toLocaleString() : height}</div>
          <div className="stat-sub">blocks synced</div>
        </div>
      </div>

      {/* ── Address + Transactions ──────────────── */}
      <div className="grid-main">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
          <Address data={data.address} loading={loading} />
          <Transactions data={data.transfers} loading={loading} count={txCount} />
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
          <Processes data={data.processes} loading={loading} onRefresh={fetchAll} />
        </div>
      </div>

      {/* ── RPC Console ────────────────────────── */}
      <div className="grid-bottom">
        <RpcForm />
        <div className="card">
          <div className="card-header">
            <div className="card-title">
              <div className="card-icon blue">ⓘ</div>
              Quick Info
            </div>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <InfoRow label="Network" value="Testnet" />
            <InfoRow label="Wallet Type" value="View-Only" badge="green" />
            <InfoRow label="API" value="http://localhost:8000" />
            <InfoRow label="Daemon RPC" value="localhost:28081" />
            <InfoRow label="Wallet RPC" value="localhost:18083" />
            <InfoRow label="Processes" value={`${procList.length} running`} />
            <InfoRow label="Transactions" value={`${txCount} total`} />
            {lastRefresh && (
              <InfoRow label="Last Update" value={lastRefresh.toLocaleTimeString()} />
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

function InfoRow({ label, value, badge }) {
  return (
    <div style={{
      display: 'flex', justifyContent: 'space-between', alignItems: 'center',
      padding: '8px 0', borderBottom: '1px solid var(--border)'
    }}>
      <span style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>{label}</span>
      {badge ? (
        <span className={`badge ${badge}`}>{value}</span>
      ) : (
        <span style={{ fontFamily: 'var(--font-mono)', fontSize: '0.85rem' }}>{value}</span>
      )}
    </div>
  )
}
