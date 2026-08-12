import React, { useState } from 'react'

export default function Address({ data, loading }) {
  const [copied, setCopied] = useState(false)
  const address = data?.result?.address

  function handleCopy() {
    if (!address) return
    navigator.clipboard.writeText(address).then(() => {
      setCopied(true)
      setTimeout(() => setCopied(false), 2000)
    })
  }

  return (
    <div className="card">
      <div className="card-header">
        <div className="card-title">
          <div className="card-icon orange">⊞</div>
          Primary Address
        </div>
        {address && (
          <button className="btn btn-sm" onClick={handleCopy}>
            {copied ? '✓ Copied' : 'Copy'}
          </button>
        )}
      </div>
      {loading && !address ? (
        <div className="loading-bar" />
      ) : address ? (
        <div className={`address-box ${copied ? 'copied' : ''}`} onClick={handleCopy}>
          {address}
          <span className="copy-hint">{copied ? 'Copied!' : 'Click to copy'}</span>
        </div>
      ) : (
        <div style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>
          Unable to retrieve address
        </div>
      )}
    </div>
  )
}
