const express = require('express');
const router = express.Router();
const cartController = require('../controllers/cart.controller');

router.get('/cart', cartController.getCart);
router.post('/cart', cartController.addToCart);
router.put('/cart', cartController.updateQuantity);
router.delete('/cart', cartController.removeFromCart);
router.delete('/cart/clear', cartController.clearCart);

module.exports = router;
