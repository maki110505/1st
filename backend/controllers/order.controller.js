const Order = require('../models/order.model');
const { handleError } = require('../utils/errorHandler');

const orderController = {
  async createOrder(req, res) {
    try {
      const { userId, totalPrice } = req.body;
      if (!userId || totalPrice === undefined) {
        return res.status(400).json({ message: 'User ID and total price are required' });
      }

      const orderId = await Order.createOrder(userId, parseFloat(totalPrice));
      res.status(201).json({
        message: 'Order placed successfully',
        orderId: orderId
      });
    } catch (error) {
      if (error.message === 'Cart is empty') {
        return res.status(400).json({ message: 'Cannot place order with an empty cart' });
      }
      handleError(res, error, 'Failed to place order');
    }
  },

  async getUserOrders(req, res) {
    try {
      const { userId } = req.query;
      if (!userId) {
        return res.status(400).json({ message: 'User ID is required' });
      }

      const orders = await Order.getOrders(userId);
      res.json(orders);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve orders');
    }
  },

  async getOrderDetails(req, res) {
    try {
      const { id } = req.params;
      const { userId } = req.query;

      if (!id || !userId) {
        return res.status(400).json({ message: 'Order ID and User ID are required' });
      }

      const details = await Order.getOrderDetails(id, userId);
      if (!details) {
        return res.status(404).json({ message: 'Order not found' });
      }

      res.json(details);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve order details');
    }
  }
};

module.exports = orderController;
