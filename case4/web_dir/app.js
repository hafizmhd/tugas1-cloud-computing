import express from 'express';
import mysql from 'mysql2/promise';
import path from 'node:path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const port = 3000;

// Janlup ganti ke process.env
const dbConfig = {
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  database: process.env.DB_NAME,
  password: process.env.DB_PASS,
};

app.use('/public', express.static('public'));

app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, '/public/index.html'));
});

app.get('/api/weather', async (req, res) => {
  let connection;
  try {
    connection = await mysql.createConnection(dbConfig);

    const sql = `
      SELECT time, temperature_2m, weather_code, precipitation_probability, is_day 
      FROM weather_hourly
      WHERE time >= NOW()
      LIMIT 24
    `;

    const [results] = await connection.execute(sql);

    res.json(results);
  } catch (error) {
    console.log(error);
    res.status(500).json({ error: 'Failed to fetch data from database' });
  } finally {
    if (connection) {
      await connection.end();
    }
  }
});

app.listen(port, () => {
  console.log(`Example app listening on port ${port}`);
});
