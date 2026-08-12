import React from 'react'

function formatXMR(atomic) {
  return (atomic / 1e12).toFixed(6)
}

function formatTime(ts) {
  if (!ts) return '—'
  const d = new Date(ts * 1000)
  return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric' }) +
    ' ' + d.toLocaleTimeString(undefined, { hour: '2-digit', minute: '2-digit' })
}

const DIRECTION_ICONS = { in: '↓', out: '↑', pending: '⏳', failed: '✕' }
const DIRECTION_LABELS = { in: 'Received', out: 'Sent', pending: 'Pending', failed: 'Failed' }

function TxItem({ tx, type }) {
  return (
    <div className="tx-item">
      <div className="tx-left">
        <div className={`tx-direction ${type}`}>{DIRECTION_ICONS[type]}</div>
        <div className="tx-info">
          <div className="tx-id" title={tx.txid}>{tx.txid}</div>
          <div className="tx-meta">
            {DIRECTION_LABELS[type]} · {tx.height ? `Block ${tx.height.toLocaleString()}` : 'Unconfirmed'}
            {tx.timestamp ? ` · ${formatTime(tx.timestamp)}` : ''}
          </div>
        </div>
      </div>
      <div className="tx-right">
        <div className={`tx-amount ${type}`}>
          {type === 'in' ? '+' : type === 'out' ? '−' : ''}{formatXMR(tx.amount)} XMR
        </div>
        {tx.confirmations !== undefined && (
          <div className="tx-confirmations">{tx.confirmations} conf.</div>
        )}
      </div>
    </div>
  )
}

function TxSection({ txList, type }) {
  if (!txList || txList.length === 0) return null
  return (
    <>
      <div className="tx-section-label">{DIRECTION_LABELS[type]} ({txList.length})</div>
      {txList.map((tx, i) => <TxItem key={tx.txid || i} tx={tx} type={type} />)}
    </>
  )
}

export default function Transactions({ data, loading, count }) {
  const result = data?.result || {}

  return (
    <div className="card">
      <div className="card-header">
        <div className="card-title">
          <div className="card-icon green">⇄</div>
          Transactions
        </div>
        {count > 0 && <span className="badge blue">{count}</span>}
      </div>
      {loading && !data ? (
        <div className="loading-bar" />
      ) : count === 0 ? (
        <div className="tx-empty">No transactions found</div>
      ) : (
        <div className="tx-list">
          <TxSection txList={result.in} type="in" />
          <TxSection txList={result.out} type="out" />
          <TxSection txList={result.pending} type="pending" />
          <TxSection txList={result.failed} type="failed" />
        </div>
      )}
    </div>
  )
}
