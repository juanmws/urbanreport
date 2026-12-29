const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../db/pool');
const AppError = require('../utils/AppError');
const { isValidEmail } = require('../utils/validators');
const config = require('../config');

function signToken(user) {
  return jwt.sign({ id: user.id, role: user.role }, config.JWT_SECRET, { expiresIn: config.JWT_EXPIRES });
}

function publicUser(u) {
  return { id: u.id, name: u.name, email: u.email, role: u.role, points: u.points };
}

async function register(req, res, next) {
  try {
    const { name, email, password } = req.body;
    if (!name || !name.trim()) throw new AppError(400, 'El nombre es obligatorio');
    if (!isValidEmail(email)) throw new AppError(400, 'Correo invalido');
    if (!password || password.length < 6) throw new AppError(400, 'La contrasena debe tener al menos 6 caracteres');

    const normalizedEmail = email.toLowerCase();
    const exists = await pool.query('SELECT 1 FROM users WHERE email = $1', [normalizedEmail]);
    if (exists.rows.length) throw new AppError(409, 'El correo ya esta registrado');

    const hash = await bcrypt.hash(password, 10);
    const result = await pool.query(
      `INSERT INTO users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING *`,
      [name.trim(), normalizedEmail, hash]
    );
    const user = result.rows[0];
    res.status(201).json({ token: signToken(user), user: publicUser(user) });
  } catch (err) {
    next(err);
  }
}

async function login(req, res, next) {
  try {
    const { email, password } = req.body;
    if (!isValidEmail(email) || !password) throw new AppError(400, 'Correo y contrasena son obligatorios');

    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email.toLowerCase()]);
    const user = result.rows[0];
    if (!user || !(await bcrypt.compare(password, user.password_hash))) {
      throw new AppError(401, 'Correo o contrasena incorrectos');
    }
    res.json({ token: signToken(user), user: publicUser(user) });
  } catch (err) {
    next(err);
  }
}

module.exports = { register, login };
