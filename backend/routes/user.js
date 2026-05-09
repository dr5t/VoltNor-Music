const express = require('express');
const User = require('../models/User');
const Song = require('../models/Song');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// GET /user/liked-songs - Get user's liked songs
router.get('/liked-songs', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.user.userId).populate('liked_songs');
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json(user.liked_songs);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /user/like-song/:id - Like a song
router.post('/like-song/:id', authMiddleware, async (req, res) => {
  try {
    const songId = req.params.id;
    const user = await User.findById(req.user.userId);
    if (!user) return res.status(404).json({ message: 'User not found' });

    if (!user.liked_songs.includes(songId)) {
      user.liked_songs.push(songId);
      await user.save();
    }
    res.json({ message: 'Song liked', liked_songs: user.liked_songs });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// DELETE /user/like-song/:id - Unlike a song
router.delete('/like-song/:id', authMiddleware, async (req, res) => {
  try {
    const songId = req.params.id;
    const user = await User.findById(req.user.userId);
    if (!user) return res.status(404).json({ message: 'User not found' });

    user.liked_songs = user.liked_songs.filter(id => id.toString() !== songId);
    await user.save();
    res.json({ message: 'Song unliked', liked_songs: user.liked_songs });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /user/recently-played - Get user's recently played songs
router.get('/recently-played', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.user.userId).populate('recently_played');
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json(user.recently_played);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /user/recently-played/:id - Add to recently played
router.post('/recently-played/:id', authMiddleware, async (req, res) => {
  try {
    const songId = req.params.id;
    const user = await User.findById(req.user.userId);
    if (!user) return res.status(404).json({ message: 'User not found' });

    // Remove if already exists to move to top
    user.recently_played = user.recently_played.filter(id => id.toString() !== songId);
    
    // Add to beginning
    user.recently_played.unshift(songId);
    
    // Limit to 20 songs
    if (user.recently_played.length > 20) {
      user.recently_played = user.recently_played.slice(0, 20);
    }
    
    await user.save();
    res.json({ message: 'Recently played updated', recently_played: user.recently_played });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
