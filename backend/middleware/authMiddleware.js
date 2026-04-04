const jwt = require('jsonwebtoken');

module.exports = function(req, res, next) {
  const token = req.header('Authorization');
  if (!token) {
    return res.status(401).json({ message: 'No token, authorization denied' });
  }

  try {
    let bearerToken = token;
    if (token.startsWith('Bearer ')) {
      bearerToken = token.split(' ')[1];
    }
    const decoded = jwt.verify(bearerToken, process.env.JWT_SECRET || 'secret');
    req.user = decoded; // Should contain { userId: '...' }
    next();
  } catch (err) {
    res.status(401).json({ message: 'Token is not valid' });
  }
};
