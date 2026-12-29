require('dotenv').config();

module.exports = {
  PORT: Number(process.env.PORT) || 3000,
  JWT_SECRET: process.env.JWT_SECRET || 'dev-secret-cambia-esto',
  JWT_EXPIRES: process.env.JWT_EXPIRES || '7d',
};
