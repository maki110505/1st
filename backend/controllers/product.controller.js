const Product = require('../models/product.model');
const { handleError } = require('../utils/errorHandler');

const productController = {
  async getAll(req, res) {
    try {
      const products = await Product.getAll();
      res.json(products);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve products');
    }
  },

  async getById(req, res) {
    try {
      const { id } = req.params;
      const product = await Product.getById(id);
      if (!product) {
        return res.status(404).json({ message: 'Product not found' });
      }
      res.json(product);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve product');
    }
  },

  async create(req, res) {
    try {
      const { name, price, description, category_id, stock } = req.body;
      if (!name || !price || !req.file) {
        return res.status(400).json({ message: 'Name, price, and image are required' });
      }

      const imageFilename = req.file.filename;
      const insertId = await Product.create({
        name,
        price: parseFloat(price),
        image_url: imageFilename,
        description: description || '',
        category_id: category_id ? parseInt(category_id) : null,
        stock: stock !== undefined ? parseInt(stock) : 10
      });

      res.status(201).json({
        message: 'Product added',
        id: insertId
      });
    } catch (error) {
      handleError(res, error, 'Failed to add product');
    }
  },

  async update(req, res) {
    try {
      const { id } = req.params;
      const { name, price, description, category_id, stock } = req.body;

      if (!name || !price) {
        return res.status(400).json({ message: 'Name and price are required' });
      }

      const updateData = {
        name,
        price: parseFloat(price),
        description: description || '',
        category_id: category_id ? parseInt(category_id) : null
      };

      if (stock !== undefined) {
        updateData.stock = parseInt(stock);
      }

      if (req.file) {
        updateData.image_url = req.file.filename;
      }

      const success = await Product.update(id, updateData);
      if (!success) {
        return res.status(404).json({ message: 'Product not found or no changes made' });
      }

      res.json({ message: 'Product updated' });
    } catch (error) {
      handleError(res, error, 'Failed to update product');
    }
  },

  async delete(req, res) {
    try {
      const { id } = req.params;
      const success = await Product.delete(id);
      if (!success) {
        return res.status(404).json({ message: 'Product not found' });
      }
      res.json({ message: 'Product deleted' });
    } catch (error) {
      handleError(res, error, 'Failed to delete product');
    }
  }
};

module.exports = productController;
