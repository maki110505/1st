const Cart = require('../models/cart.model');
const { handleError, handleSuccess } = require('../utils/errorHandler');

const cartController = {
  async getCart(req, res) {
    try {
      const { userId } = req.query;
      if (!userId) {
        return res.status(400).json({ message: 'User ID is required' });
      }

      const cart = await Cart.getCart(userId);
      res.json(cart);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve cart items');
    }
  },

  async addToCart(req, res) {
    try {
      const { userId, productId, quantity } = req.body;
      if (!userId || !productId) {
        return res.status(400).json({ message: 'User ID and Product ID are required' });
      }

      const qty = parseInt(quantity) || 1;
      const success = await Cart.addToCart(userId, productId, qty);
      if (success) {
        res.status(201).json({ message: 'Product added to cart' });
      } else {
        res.status(400).json({ message: 'Failed to add product to cart' });
      }
    } catch (error) {
      handleError(res, error, 'Failed to add to cart');
    }
  },

  async updateQuantity(req, res) {
    try {
      const { userId, productId, quantity } = req.body;
      if (!userId || !productId || quantity === undefined) {
        return res.status(400).json({ message: 'User ID, Product ID, and quantity are required' });
      }

      const qty = parseInt(quantity);
      if (qty <= 0) {
        // If qty is <= 0, remove from cart
        await Cart.removeFromCart(userId, productId);
        return res.json({ message: 'Product removed from cart due to zero quantity' });
      }

      const success = await Cart.updateQuantity(userId, productId, qty);
      if (success) {
        res.json({ message: 'Cart quantity updated' });
      } else {
        res.status(404).json({ message: 'Cart item not found or no changes made' });
      }
    } catch (error) {
      handleError(res, error, 'Failed to update quantity');
    }
  },

  async removeFromCart(req, res) {
    try {
      const { userId, productId } = req.body;
      if (!userId || !productId) {
        return res.status(400).json({ message: 'User ID and Product ID are required' });
      }

      const success = await Cart.removeFromCart(userId, productId);
      if (success) {
        res.json({ message: 'Product removed from cart' });
      } else {
        res.status(404).json({ message: 'Cart item not found' });
      }
    } catch (error) {
      handleError(res, error, 'Failed to remove from cart');
    }
  },

  async clearCart(req, res) {
    try {
      const { userId } = req.body;
      if (!userId) {
        return res.status(400).json({ message: 'User ID is required' });
      }

      await Cart.clearCart(userId);
      res.json({ message: 'Cart cleared successfully' });
    } catch (error) {
      handleError(res, error, 'Failed to clear cart');
    }
  }
};

module.exports = cartController;
