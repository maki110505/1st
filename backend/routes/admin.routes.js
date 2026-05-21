const express = require('express');
const router = express.Router();
const db = require('../config/db');

// --- 1. Order Oversight ---

// Get all orders in the system
router.get('/admin/orders', async (req, res) => {
  try {
    const ordersQuery = `
      SELECT o.id, o.total_price, o.status, o.created_at, u.name AS user_name, u.email AS user_email
      FROM orders o
      JOIN users u ON o.user_id = u.id
      ORDER BY o.id DESC
    `;
    const [orders] = await db.query(ordersQuery);

    // Fetch items for each order
    for (let order of orders) {
      const itemsQuery = `
        SELECT oi.product_id, oi.quantity, oi.price, p.name, p.image_url
        FROM order_items oi
        JOIN products p ON oi.product_id = p.id
        WHERE oi.order_id = ?
      `;
      const [items] = await db.query(itemsQuery);
      order.items = items;
    }

    res.json(orders);
  } catch (error) {
    res.status(500).json({ message: 'Failed to retrieve all orders', error: error.message });
  }
});

// Update order status
router.put('/admin/orders/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!status) {
      return res.status(400).json({ message: 'Status is required' });
    }

    const query = 'UPDATE orders SET status = ? WHERE id = ?';
    const [result] = await db.query(query, [status, id]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'Order not found' });
    }

    res.json({ message: 'Order status updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to update order status', error: error.message });
  }
});

// --- 2. Analytics & Reports ---

router.get('/admin/analytics', async (req, res) => {
  try {
    const [revenueRow] = await db.query("SELECT SUM(total_price) AS val FROM orders WHERE status != 'Cancelled' AND status != 'Refunded'");
    const [aovRow] = await db.query("SELECT AVG(total_price) AS val FROM orders WHERE status != 'Cancelled' AND status != 'Refunded'");
    const [totalOrders] = await db.query("SELECT COUNT(*) AS val FROM orders");
    const [totalUsers] = await db.query("SELECT COUNT(*) AS val FROM users");
    const [outOfStock] = await db.query("SELECT COUNT(*) AS val FROM products WHERE stock = 0");

    const topSellingQuery = `
      SELECT p.id, p.name, SUM(oi.quantity) AS sold_qty, SUM(oi.quantity * oi.price) AS revenue
      FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      JOIN orders o ON oi.order_id = o.id
      WHERE o.status != 'Cancelled' AND o.status != 'Refunded'
      GROUP BY p.id, p.name
      ORDER BY sold_qty DESC
      LIMIT 5
    `;
    const [topSelling] = await db.query(topSellingQuery);

    res.json({
      revenue: parseFloat(revenueRow[0].val || 0),
      aov: parseFloat(aovRow[0].val || 0),
      totalOrders: totalOrders[0].val,
      totalUsers: totalUsers[0].val,
      outOfStock: outOfStock[0].val,
      topSelling: topSelling
    });
  } catch (error) {
    res.status(500).json({ message: 'Failed to retrieve analytics', error: error.message });
  }
});

// --- 3. System Settings ---

router.get('/admin/settings', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT key_name, value_text FROM system_settings');
    const settings = {};
    rows.forEach(r => {
      settings[r.key_name] = r.value_text;
    });
    res.json(settings);
  } catch (error) {
    res.status(500).json({ message: 'Failed to retrieve settings', error: error.message });
  }
});

router.put('/admin/settings', async (req, res) => {
  try {
    const settings = req.body;
    for (let key in settings) {
      await db.query('INSERT INTO system_settings (key_name, value_text) VALUES (?, ?) ON DUPLICATE KEY UPDATE value_text = ?', [key, settings[key].toString(), settings[key].toString()]);
    }
    res.json({ message: 'Settings updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to update settings', error: error.message });
  }
});

// --- 4. User Role Management ---

router.get('/admin/users', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT id, name, email, role FROM users ORDER BY id ASC');
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: 'Failed to retrieve users', error: error.message });
  }
});

router.put('/admin/users/:id/role', async (req, res) => {
  try {
    const { id } = req.params;
    const { role } = req.body;

    if (!role) {
      return res.status(400).json({ message: 'Role is required' });
    }

    const [result] = await db.query('UPDATE users SET role = ? WHERE id = ?', [role, id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    res.json({ message: 'User role updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to update user role', error: error.message });
  }
});

module.exports = router;
