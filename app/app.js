const express = require('express');
const client = require('prom-client');

function createApp(pool) {
  const app = express();
  const registry = new client.Registry();
  client.collectDefaultMetrics({ register: registry });
  const requests = new client.Counter({
    name: 'http_requests_total', help: 'HTTP requests', labelNames: ['status'], registers: [registry],
  });
  app.use((req, res, next) => {
    res.on('finish', () => requests.inc({ status: res.statusCode }));
    next();
  });
  app.use(express.json({ limit: '10kb' }));

  const wrap = (fn) => (req, res) => fn(req, res).catch((err) => {
    console.error(err.message);
    res.status(500).json({ error: 'internal error' });
  });

  app.get('/healthz', wrap(async (req, res) => {
    await pool.query('SELECT 1');
    res.json({ status: 'ok' });
  }));
  app.get('/notes', wrap(async (req, res) => {
    const { rows } = await pool.query('SELECT id, body, created_at FROM notes ORDER BY id DESC LIMIT 50');
    res.json(rows);
  }));
  app.post('/notes', wrap(async (req, res) => {
    const body = req.body && req.body.body;
    if (typeof body !== 'string' || !body.trim()) return res.status(400).json({ error: 'body is required' });
    const { rows } = await pool.query('INSERT INTO notes (body) VALUES ($1) RETURNING id, body', [body]);
    res.status(201).json(rows[0]);
  }));
  app.get('/metrics', async (req, res) => {
    res.type(registry.contentType).send(await registry.metrics());
  });
  return app;
}
module.exports = { createApp };
