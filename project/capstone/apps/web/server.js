// BlueLeaf web frontend (Node + Express). Serves a tiny index page that
// talks to the API on the path configured by API_URL.
const express = require('express');
const app = express();
const port = process.env.PORT || process.env.WEBSITES_PORT || 3000;
const apiUrl = process.env.API_URL || 'http://localhost:3001';

app.get('/', (_req, res) => {
  res.type('html').send(`
    <!doctype html>
    <html><head><title>BlueLeaf Bookstore</title></head>
    <body>
      <h1>BlueLeaf Bookstore</h1>
      <p>API: <code>${apiUrl}</code></p>
      <p><a href="/api/books">List books (via Front Door)</a></p>
    </body></html>
  `);
});

app.get('/healthz', (_req, res) => res.status(200).json({ ok: true }));

app.listen(port, () => console.log(`web listening on :${port}`));
