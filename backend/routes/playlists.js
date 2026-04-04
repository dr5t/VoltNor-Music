const express = require('express');
const Playlist = require('../models/Playlist');
const auth = require('../middleware/authMiddleware');

const router = express.Router();

// POST /playlist - Create a new playlist
router.post('/', auth, async (req, res) => {
  try {
    const { name, user_id } = req.body;
    // Note: auth middleware adds req.user, so we should probably use req.user.id
    const uid = user_id || req.user.id;
    const playlist = new Playlist({ name, user_id: uid, songs: [] });
    await playlist.save();
    res.status(201).json(playlist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /playlist
router.get('/', auth, async (req, res) => {
  try {
    const playlists = await Playlist.find().populate('songs');
    res.json(playlists);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /playlist/:id
router.get('/:id', auth, async (req, res) => {
  try {
    const playlist = await Playlist.findById(req.params.id).populate('songs');
    if (!playlist) return res.status(404).json({ message: 'Playlist not found' });
    res.json(playlist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// DELETE /playlist/:id
router.delete('/:id', auth, async (req, res) => {
  try {
    const playlist = await Playlist.findByIdAndDelete(req.params.id);
    if (!playlist) return res.status(404).json({ message: 'Playlist not found' });
    res.json({ message: 'Playlist deleted' });
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /playlist/:id/add-song
router.post('/:id/add-song', auth, async (req, res) => {
  try {
    const { song_id } = req.body;
    const playlist = await Playlist.findById(req.params.id);
    if (!playlist) return res.status(404).json({ message: 'Playlist not found' });
    
    if (!playlist.songs.map(id => id.toString()).includes(song_id)) {
      playlist.songs.push(song_id);
      await playlist.save();
    }
    
    res.json(playlist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
