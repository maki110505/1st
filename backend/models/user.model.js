const db = require('../config/db');

const User = {
  async findByEmail(email) {
    const query = 'SELECT * FROM users WHERE email = ?';
    const [rows] = await db.query(query, [email]);
    return rows[0] || null;
  },

  async findById(id) {
    const query = 'SELECT id, email, name, role FROM users WHERE id = ?';
    const [rows] = await db.query(query, [id]);
    return rows[0] || null;
  },

  async create(data) {
    const { email, password, name } = data;
    const query = 'INSERT INTO users (email, password, name) VALUES (?, ?, ?)';
    const [result] = await db.query(query, [email, password, name]);
    return result.insertId;
  },

  async update(id, data) {
    const { name, email, password } = data;
    const fields = [];
    const values = [];

    if (name !== undefined) { fields.push('name = ?'); values.push(name); }
    if (email !== undefined) { fields.push('email = ?'); values.push(email); }
    if (password !== undefined && password.trim() !== '') { fields.push('password = ?'); values.push(password); }

    if (fields.length === 0) return false;

    values.push(id);
    const query = `UPDATE users SET ${fields.join(', ')} WHERE id = ?`;
    const [result] = await db.query(query, values);
    return result.affectedRows > 0;
  }
};

module.exports = User;
