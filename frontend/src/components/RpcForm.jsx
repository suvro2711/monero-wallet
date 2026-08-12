import React, { useState } from 'react'
import { callRpc } from '../api'

export default function RpcForm() {
  const [method, setMethod] = useState('get_balance')
  const [params, setParams] = useState('{}')
  const [result, setResult] = useState(null)
  const [loading, setLoading] = useState(false)

  async function submit(e) {
    e.preventDefault()
    let parsed = {}
    try { parsed = JSON.parse(params) } catch {
      setResult({ error: 'Invalid JSON in params' })
      return
    }
    setLoading(true)
    const res = await callRpc(method, parsed)
    setResult(res)
    setLoading(false)
  }

  const quickMethods = [
    'get_balance', 'get_address', 'get_height',
    'get_transfers', 'get_version'
  ]

  return (
    <div className="card">
      <div className="card-header">
        <div className="card-title">
          <div className="card-icon yellow">⌨</div>
          RPC Console
        </div>
      </div>

      <form className="rpc-form" onSubmit={submit}>
        <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', marginBottom: 4 }}>
          {quickMethods.map(m => (
            <button
              type="button" key={m}
              className={`btn btn-sm ${m === method ? 'btn-primary' : ''}`}
              onClick={() => setMethod(m)}
            >
              {m}
            </button>
          ))}
        </div>

        <div className="input-group">
          <label>Method</label>
          <input
            className="input-field"
            value={method}
            onChange={e => setMethod(e.target.value)}
            placeholder="e.g. get_balance"
          />
        </div>

        <div className="input-group">
          <label>Params (JSON)</label>
          <textarea
            className="input-field"
            rows={3}
            value={params}
            onChange={e => setParams(e.target.value)}
            placeholder='{"account_index": 0}'
          />
        </div>

        <button type="submit" className="btn btn-primary" disabled={loading}>
          {loading ? <><span className="loading-spinner" /> Calling...</> : '▶ Execute'}
        </button>
      </form>

      {result && (
        <div style={{ marginTop: 16 }}>
          <div style={{
            fontSize: '0.75rem', fontWeight: 600, textTransform: 'uppercase',
            letterSpacing: '0.06em', color: 'var(--text-secondary)', marginBottom: 8
          }}>
            Response
          </div>
          <div className="rpc-result">
            {JSON.stringify(result, null, 2)}
          </div>
        </div>
      )}
    </div>
  )
}
