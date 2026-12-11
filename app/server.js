const { Pool } = require('pg');
const { createApp } = require('./app');

const pool = new Pool(); // reads PGHOST, PGUSER, PGPASSWORD, PGDATABASE
pool.on('error', (err) => console.error(err.message)); // do not crash if the DB restarts
const server = createApp(pool).listen(3000, () => console.log('listening on 3000'));
process.on('SIGTERM', () => server.close(() => pool.end()));
