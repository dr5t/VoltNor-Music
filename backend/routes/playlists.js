const express = require('express');
const Playlist = require('../models/Playlist');
const auth = require('../middleware/authMiddleware');

const router = express.Router();

// POST /playlist - Create a new playlist
router.post('/', auth, async (req, res) => {
  try {
    const { name } = req.body;
    const playlist = new Playlist({ name, user_id: req.user.userId, songs: [] });
    await playlist.save();
    res.status(201).json(playlist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /playlist - Get all playlists for the logged-in user
router.get('/', auth, async (req, res) => {
  try {
    const playlists = await Playlist.find({ user_id: req.user.userId }).populate('songs');
    res.json(playlists);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /playlist/:id
router.get('/:id', auth, async (req, res) => {
  try {
    const playlist = await Playlist.findOne({ _id: req.params.id, user_id: req.user.userId }).populate('songs');
    if (!playlist) return res.status(404).json({ message: 'Playlist not found' });
    res.json(playlist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// DELETE /playlist/:id
router.delete('/:id', auth, async (req, res) => {
  try {
    const playlist = await Playlist.findOneAndDelete({ _id: req.params.id, user_id: req.user.userId });
    if (!playlist) return res.status(404).json({ message: 'Playlist not found or unauthorized' });
    res.json({ message: 'Playlist deleted' });
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /playlist/:id/add-song
router.post('/:id/add-song', auth, async (req, res) => {
  try {
    const { song_id } = req.body;
    const playlist = await Playlist.findOne({ _id: req.params.id, user_id: req.user.userId });
    if (!playlist) return res.status(404).json({ message: 'Playlist not found' });
    
    if (!playlist.songs.map(id => id.toString()).includes(song_id)) {
      playlist.songs.push(song_id);
      await playlist.save();
    }
    
    const updatedPlaylist = await Playlist.findById(playlist._id).populate('songs');
    res.json(updatedPlaylist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /playlist/:id/remove-song
router.post('/:id/remove-song', auth, async (req, res) => {
  try {
    const { song_id } = req.body;
    const playlist = await Playlist.findOne({ _id: req.params.id, user_id: req.user.userId });
    if (!playlist) return res.status(404).json({ message: 'Playlist not found' });
    
    playlist.songs = playlist.songs.filter(id => id.toString() !== song_id);
    await playlist.save();
    
    const updatedPlaylist = await Playlist.findById(playlist._id).populate('songs');
    res.json(updatedPlaylist);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
