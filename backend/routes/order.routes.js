const express = require('express');
const router = express.Router();
const orderController = require('../controllers/order.controller');

router.get('/orders', orderController.getUserOrders);
router.post('/orders', orderController.createOrder);
router.get('/orders/:id', orderController.getOrderDetails);

module.exports = router;
