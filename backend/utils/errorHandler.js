const handleError = (res, error, customMessage = 'Server error', statusCode = 500) => {
  console.error(`[Error] ${customMessage}:`, error);
  return res.status(statusCode).json({
    success: false,
    message: customMessage,
    error: error.message || error
  });
};

const handleSuccess = (res, data, message = 'Success', statusCode = 200) => {
  return res.status(statusCode).json({
    success: true,
    message,
    data
  });
};

module.exports = {
  handleError,
  handleSuccess
};
