const Category = require('../models/category.model');
const { handleError } = require('../utils/errorHandler');

const categoryController = {
  async getAll(req, res) {
    try {
      const categories = await Category.getAll();
      res.json(categories);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve categories');
    }
  },

  async create(req, res) {
    try {
      const { name } = req.body;
      if (!name || !name.trim()) {
        return res.status(400).json({ message: 'Category name is required' });
      }
      const trimmed = name.trim();
      const exists = await Category.nameExists(trimmed);
      if (exists) {
        return res.status(409).json({ message: `Category "${trimmed}" already exists` });
      }
      const created = await Category.create(trimmed);
      res.status(201).json(created);
    } catch (error) {
      handleError(res, error, 'Failed to create category');
    }
  },

  async update(req, res) {
    try {
      const { id } = req.params;
      const { name } = req.body;
      if (!name || !name.trim()) {
        return res.status(400).json({ message: 'Category name is required' });
      }
      const trimmed = name.trim();
      const exists = await Category.nameExists(trimmed, parseInt(id));
      if (exists) {
        return res.status(409).json({ message: `Category "${trimmed}" already exists` });
      }
      const success = await Category.update(parseInt(id), trimmed);
      if (!success) return res.status(404).json({ message: 'Category not found' });
      res.json({ id: parseInt(id), name: trimmed });
    } catch (error) {
      handleError(res, error, 'Failed to update category');
    }
  },

  async remove(req, res) {
    try {
      const { id } = req.params;
      const success = await Category.delete(parseInt(id));
      if (!success) return res.status(404).json({ message: 'Category not found' });
      res.json({ message: 'Category deleted successfully' });
    } catch (error) {
      handleError(res, error, 'Failed to delete category');
    }
  },
};

module.exports = categoryController;
