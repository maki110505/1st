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
  },

  async updateProfile(req, res) {
    try {
      const { userId, name, email, password } = req.body;
      if (!userId) {
        return res.status(400).json({ message: 'User ID is required' });
      }

      // Check if email already registered by another user
      if (email) {
        const existing = await User.findByEmail(email);
        if (existing && existing.id !== parseInt(userId)) {
          return res.status(409).json({ message: 'Email already in use by another account' });
        }
      }

      await User.update(userId, { name, email, password });
      
      // Fetch updated user details
      const updatedUser = await User.findById(userId);
      if (!updatedUser) {
        return res.status(404).json({ message: 'User not found' });
      }

      res.json({
        message: 'Profile updated successfully',
        user: {
          id: updatedUser.id,
          email: updatedUser.email,
          name: updatedUser.name,
          role: updatedUser.role
        }
      });
    } catch (error) {
      handleError(res, error, 'Failed to update profile');
    }
  }
};

module.exports = userController;
