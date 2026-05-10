const express = require('express');
const Song = require('../models/Song');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// GET /recommendations - Get recommended songs
router.get('/', authMiddleware, async (req, res) => {
  try {
    // Basic recommendation: Return 10 random songs
    // In a real app, this would use user preferences, genres, etc.
    const recommendations = await Song.aggregate([{ $sample: { size: 10 } }]);
    res.json(recommendations);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
