const db = require('../config/db');

const Product = {
  async getAll() {
    const query = `
      SELECT p.*, c.name AS category_name 
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      ORDER BY p.id DESC
    `;
    const [rows] = await db.query(query);
    return rows;
  },

  async getById(id) {
    const query = `
      SELECT p.*, c.name AS category_name 
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.id = ?
    `;
    const [rows] = await db.query(query, [id]);
    return rows[0] || null;
  },

  async create(data) {
    const { name, price, image_url, description, category_id, stock } = data;
    const query = `
      INSERT INTO products (name, price, image_url, description, category_id, stock) 
      VALUES (?, ?, ?, ?, ?, ?)
    `;
    const [result] = await db.query(query, [name, price, image_url, description, category_id, stock !== undefined ? stock : 10]);
    return result.insertId;
  },

  async update(id, data) {
    const { name, price, image_url, description, category_id, stock } = data;
    
    // Build SQL update statement dynamically based on what was passed
    const fields = [];
    const values = [];

    if (name !== undefined) { fields.push('name = ?'); values.push(name); }
    if (price !== undefined) { fields.push('price = ?'); values.push(price); }
    if (image_url !== undefined) { fields.push('image_url = ?'); values.push(image_url); }
    if (description !== undefined) { fields.push('description = ?'); values.push(description); }
    if (category_id !== undefined) { fields.push('category_id = ?'); values.push(category_id); }
    if (stock !== undefined) { fields.push('stock = ?'); values.push(stock); }

    if (fields.length === 0) return false;

    values.push(id);
    const query = `UPDATE products SET ${fields.join(', ')} WHERE id = ?`;
    const [result] = await db.query(query, values);
    return result.affectedRows > 0;
  },

  async delete(id) {
    const query = 'DELETE FROM products WHERE id = ?';
    const [result] = await db.query(query, [id]);
    return result.affectedRows > 0;
  }
};

module.exports = Product;
