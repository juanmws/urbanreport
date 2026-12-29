const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

describe('POST /api/auth/register', () => {
  test('registra un ciudadano y devuelve token y datos sin hash', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({ name: 'Ana', email: 'ana@example.com', password: 'secret123' });
    expect(res.status).toBe(201);
    expect(res.body.token).toBeDefined();
    expect(res.body.user).toMatchObject({ name: 'Ana', email: 'ana@example.com', role: 'citizen', points: 0 });
    expect(res.body.user.password_hash).toBeUndefined();
  });

  test('rechaza correo invalido con 400', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({ name: 'Ana', email: 'no-es-correo', password: 'secret123' });
    expect(res.status).toBe(400);
    expect(res.body.error).toBeDefined();
  });

  test('rechaza contrasena de menos de 6 con 400', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({ name: 'Ana', email: 'ana2@example.com', password: '123' });
    expect(res.status).toBe(400);
  });

  test('rechaza correo duplicado con 409', async () => {
    await request(app).post('/api/auth/register').send({ name: 'Ana', email: 'dup@example.com', password: 'secret123' });
    const res = await request(app).post('/api/auth/register').send({ name: 'Otra', email: 'dup@example.com', password: 'secret123' });
    expect(res.status).toBe(409);
  });
});

describe('POST /api/auth/login', () => {
  test('inicia sesion con credenciales correctas', async () => {
    await request(app).post('/api/auth/register').send({ name: 'Ana', email: 'ana@example.com', password: 'secret123' });
    const res = await request(app).post('/api/auth/login').send({ email: 'ana@example.com', password: 'secret123' });
    expect(res.status).toBe(200);
    expect(res.body.token).toBeDefined();
    expect(res.body.user.email).toBe('ana@example.com');
  });

  test('rechaza credenciales incorrectas con 401', async () => {
    await request(app).post('/api/auth/register').send({ name: 'Ana', email: 'ana@example.com', password: 'secret123' });
    const res = await request(app).post('/api/auth/login').send({ email: 'ana@example.com', password: 'malamala' });
    expect(res.status).toBe(401);
  });
});
