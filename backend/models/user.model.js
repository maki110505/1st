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
  }
};

module.exports = User;
