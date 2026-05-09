const User = require('../models/User');

module.exports = async function(req, res, next) {
  try {
    const user = await User.findById(req.user.userId).select('role');
    if (!user || user.role !== 'admin') {
      return res.status(403).json({ message: 'Admin access required' });
    }
    req.userRole = 'admin';
    next();
  } catch (err) {
    res.status(500).json({ message: 'Authorization check failed' });
  }
};
