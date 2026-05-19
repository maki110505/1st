const Category = require('../models/category.model');
const { handleError, handleSuccess } = require('../utils/errorHandler');

const categoryController = {
  async getAll(req, res) {
    try {
      const categories = await Category.getAll();
      // Keep it simple and return the list directly, or standard response format.
      // Wait, let's keep the API lightweight. Returning the list directly is highly compatible
      // with how standard models read list responses. Or we can just return the raw array.
      // The current get('/products') returns the array directly, which is what the frontend expects!
      // Let's make sure we return raw arrays for list endpoints to avoid breaking the Flutter client structure.
      res.json(categories);
    } catch (error) {
      handleError(res, error, 'Failed to retrieve categories');
    }
  }
};

module.exports = categoryController;
