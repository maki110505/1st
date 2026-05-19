const express = require('express');
const router = express.Router();
const productController = require('../controllers/product.controller');
const upload = require('../config/multer');

router.get('/products', productController.getAll);
router.get('/products/:id', productController.getById);
router.post('/products', upload.single('image'), productController.create);
router.put('/products/:id', upload.single('image'), productController.update);
router.delete('/products/:id', productController.delete);

module.exports = router;
