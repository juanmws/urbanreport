require('dotenv').config();

const EJEMPLO = 'cambia-esto-por-un-secreto-largo-y-aleatorio';
const secreto = process.env.JWT_SECRET || (process.env.NODE_ENV === 'test' ? 'solo-para-pruebas' : '');
if (!secreto || secreto === EJEMPLO) {
  throw new Error('Falta JWT_SECRET en .env. Generar uno con: openssl rand -hex 32');
}

module.exports = {
  PORT: Number(process.env.PORT) || 3000,
  JWT_SECRET: secreto,
  JWT_EXPIRES: process.env.JWT_EXPIRES || '7d',
};
