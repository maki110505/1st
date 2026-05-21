const express = require('express');
const router = express.Router();
const userController = require('../controllers/user.controller');

router.post('/login', userController.login);
router.post('/signup', userController.signup);
router.put('/users/profile', userController.updateProfile);

module.exports = router;
