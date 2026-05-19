const User = require('../models/user.model');
const { handleError } = require('../utils/errorHandler');

const userController = {
  async login(req, res) {
    try {
      const { email, password } = req.body;
      if (!email || !password) {
        return res.status(400).json({ message: 'Email and password are required' });
      }

      const user = await User.findByEmail(email);
      if (user && user.password === password) {
        res.json({
          message: 'Login successful',
          user: {
            id: user.id,
            email: user.email,
            name: user.name,
            role: user.role || 'customer'
          }
        });
      } else {
        res.status(401).json({ message: 'Invalid credentials' });
      }
    } catch (error) {
      handleError(res, error, 'Login failed');
    }
  },

  async signup(req, res) {
    try {
      const { email, password, name } = req.body;
      if (!email || !password || !name) {
        return res.status(400).json({ message: 'All fields (email, password, name) are required' });
      }

      const existingUser = await User.findByEmail(email);
      if (existingUser) {
        return res.status(409).json({ message: 'Email already registered' });
      }

      const insertId = await User.create({ email, password, name });
      res.status(201).json({
        message: 'Signup successful',
        user: {
          id: insertId,
          email,
          name,
          role: 'customer'
        }
      });
    } catch (error) {
      handleError(res, error, 'Signup failed');
    }
  }
};

module.exports = userController;
