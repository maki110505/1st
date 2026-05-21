const db = require('../config/db');

const Order = {
  async createOrder(userId, totalPrice) {
    const connection = await db.getConnection();
    try {
      await connection.beginTransaction();

      // 1. Create the order header
      const orderQuery = `
        INSERT INTO orders (user_id, total_price, status)
        VALUES (?, ?, 'Pending')
      `;
      const [orderResult] = await connection.query(orderQuery, [userId, totalPrice]);
      const orderId = orderResult.insertId;

      // 2. Fetch all cart items to insert into order_items
      const cartQuery = `
        SELECT c.product_id, c.quantity, p.price
        FROM cart_items c
        JOIN products p ON c.product_id = p.id
        WHERE c.user_id = ?
      `;
      const [cartItems] = await connection.query(cartQuery, [userId]);

      if (cartItems.length === 0) {
        throw new Error('Cart is empty');
      }

      // 3. Insert items into order_items
      const itemQuery = `
        INSERT INTO order_items (order_id, product_id, quantity, price)
        VALUES ?
      `;
      const itemValues = cartItems.map(item => [
        orderId,
        item.product_id,
        item.quantity,
        item.price
      ]);
      await connection.query(itemQuery, [itemValues]);

      // 4. Clear user's cart
      const clearCartQuery = 'DELETE FROM cart_items WHERE user_id = ?';
      await connection.query(clearCartQuery, [userId]);

      await connection.commit();
      return orderId;
    } catch (error) {
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }
  },

  async getOrders(userId) {
    const query = `
      SELECT id, total_price, status, created_at
      FROM orders
      WHERE user_id = ?
      ORDER BY id DESC
    `;
    const [rows] = await db.query(query, [userId]);
    return rows;
  },

  async getOrderDetails(orderId, userId) {
    // 1. Fetch order header
    const headerQuery = `
      SELECT id, total_price, status, created_at
      FROM orders
      WHERE id = ? AND user_id = ?
    `;
    const [headerRows] = await db.query(headerQuery, [orderId, userId]);
    const orderHeader = headerRows[0] || null;

    if (!orderHeader) return null;

    // 2. Fetch order items
    const itemsQuery = `
      SELECT oi.product_id, oi.quantity, oi.price, p.name, p.image_url
      FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = ?
    `;
    const [itemRows] = await db.query(itemsQuery, [orderId]);
    orderHeader.items = itemRows;

    return orderHeader;
  }
};

module.exports = Order;
