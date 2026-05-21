const db = require('../config/db');

const Cart = {
  async getCart(userId) {
    const query = `
      SELECT c.product_id, c.quantity, p.name, p.price, p.image_url, cat.name AS category_name
      FROM cart_items c
      JOIN products p ON c.product_id = p.id
      LEFT JOIN categories cat ON p.category_id = cat.id
      WHERE c.user_id = ?
      ORDER BY c.id DESC
    `;
    const [rows] = await db.query(query, [userId]);
    return rows;
  },

  async addToCart(userId, productId, quantity) {
    // Insert or update on duplicate key (increment quantity)
    const query = `
      INSERT INTO cart_items (user_id, product_id, quantity)
      VALUES (?, ?, ?)
      ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)
    `;
    const [result] = await db.query(query, [userId, productId, quantity]);
    return result.affectedRows > 0;
  },

  async updateQuantity(userId, productId, quantity) {
    const query = `
      UPDATE cart_items
      SET quantity = ?
      WHERE user_id = ? AND product_id = ?
    `;
    const [result] = await db.query(query, [quantity, userId, productId]);
    return result.affectedRows > 0;
  },

  async removeFromCart(userId, productId) {
    const query = `
      DELETE FROM cart_items
      WHERE user_id = ? AND product_id = ?
    `;
    const [result] = await db.query(query, [userId, productId]);
    return result.affectedRows > 0;
  },

  async clearCart(userId) {
    const query = `
      DELETE FROM cart_items
      WHERE user_id = ?
    `;
    const [result] = await db.query(query, [userId]);
    return result.affectedRows > 0;
  }
};

module.exports = Cart;
