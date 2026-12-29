const request = require('supertest');
const bcrypt = require('bcrypt');
const app = require('../../src/app');
const pool = require('../../src/db/pool');

async function resetDb() {
  await pool.query('TRUNCATE report_status_history, reports, users RESTART IDENTITY CASCADE');
}

async function createCitizen(overrides = {}) {
  const email = (overrides.email || `u${Date.now()}${Math.random().toString(36).slice(2, 7)}@example.com`).toLowerCase();
  const password = overrides.password || 'secret123';
  const name = overrides.name || 'Ciudadano Test';
  const res = await request(app).post('/api/auth/register').send({ name, email, password });
  return { token: res.body.token, user: res.body.user, email, password };
}

async function createAdmin(overrides = {}) {
  const email = (overrides.email || `admin${Date.now()}${Math.random().toString(36).slice(2, 7)}@example.com`).toLowerCase();
  const password = overrides.password || 'admin123';
  const hash = await bcrypt.hash(password, 10);
  await pool.query(
    `INSERT INTO users (name, email, password_hash, role) VALUES ($1, $2, $3, 'admin')`,
    ['Admin Test', email, hash]
  );
  const login = await request(app).post('/api/auth/login').send({ email, password });
  return { token: login.body.token, user: login.body.user, email, password };
}

async function insertReport(userId, overrides = {}) {
  const r = {
    type: 'basura acumulada',
    title: 'Reporte de prueba',
    description: 'Descripcion de prueba',
    photo_url: '/uploads/x.png',
    latitude: 8.98,
    longitude: -79.52,
    address_ref: null,
    status: 'pendiente',
    ...overrides,
  };
  const res = await pool.query(
    `INSERT INTO reports (user_id, type, title, description, photo_url, latitude, longitude, address_ref, status)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING *`,
    [userId, r.type, r.title, r.description, r.photo_url, r.latitude, r.longitude, r.address_ref, r.status]
  );
  return res.rows[0];
}

module.exports = { app, pool, request, resetDb, createCitizen, createAdmin, insertReport };
