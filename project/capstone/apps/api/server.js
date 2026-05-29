// BlueLeaf REST API. Demo only — pretends to query the DB and storage.
// Real implementation would use pg + @azure/storage-blob with managed identity.
const express = require('express');
const os = require('os');
const app = express();
const port = process.env.PORT || process.env.WEBSITES_PORT || 3000;

app.get('/healthz', (_req, res) => res.status(200).json({ ok: true, host: os.hostname() }));

app.get('/api/books', (_req, res) => {
  // In a real app: SELECT * FROM books WHERE archived = false LIMIT 50;
  res.json([
    { id: 1, title: 'Site Reliability Engineering', author: 'Beyer et al.' },
    { id: 2, title: 'Accelerate', author: 'Forsgren, Humble, Kim' },
    { id: 3, title: 'The Phoenix Project', author: 'Gene Kim' }
  ]);
});

app.get('/api/env', (_req, res) => {
  res.json({
    DB_HOST: process.env.DB_HOST || '(unset)',
    STORAGE_ACCOUNT: process.env.STORAGE_ACCOUNT || '(unset)',
    NODE_ENV: process.env.NODE_ENV || '(unset)'
  });
});

app.listen(port, () => console.log(`api listening on :${port}`));
