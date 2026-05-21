const db = require('../config/db');

const Category = {
  async getAll() {
    const [rows] = await db.query('SELECT * FROM categories ORDER BY name ASC');
    return rows;
  },

  async getById(id) {
    const [rows] = await db.query('SELECT * FROM categories WHERE id = ?', [id]);
    return rows[0] || null;
  },

  async create(name) {
    const [result] = await db.query(
      'INSERT INTO categories (name) VALUES (?)',
      [name]
    );
    return { id: result.insertId, name };
  },

  async update(id, name) {
    const [result] = await db.query(
      'UPDATE categories SET name = ? WHERE id = ?',
      [name, id]
    );
    return result.affectedRows > 0;
  },

  async delete(id) {
    // Nullify any products referencing this category before deleting
    await db.query('UPDATE products SET category_id = NULL WHERE category_id = ?', [id]);
    const [result] = await db.query('DELETE FROM categories WHERE id = ?', [id]);
    return result.affectedRows > 0;
  },

  async nameExists(name, excludeId = null) {
    const query = excludeId
      ? 'SELECT id FROM categories WHERE LOWER(name) = LOWER(?) AND id != ?'
      : 'SELECT id FROM categories WHERE LOWER(name) = LOWER(?)';
    const params = excludeId ? [name, excludeId] : [name];
    const [rows] = await db.query(query, params);
    return rows.length > 0;
  },
};

module.exports = Category;
