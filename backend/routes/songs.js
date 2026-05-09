const express = require('express');
const Song = require('../models/Song');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');

const router = express.Router();

// GET /songs - Get all songs
router.get('/', async (req, res) => {
  try {
    const songs = await Song.find().sort({ createdAt: -1 });
    res.json(songs);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /songs/search?q=
router.get('/search', async (req, res) => {
  try {
    const query = req.query.q;
    if (!query) {
      return res.json([]);
    }
    const songs = await Song.find({
      $or: [
        { title: { $regex: query, $options: 'i' } },
        { artist: { $regex: query, $options: 'i' } },
        { album: { $regex: query, $options: 'i' } },
        { genre: { $regex: query, $options: 'i' } },
      ]
    });
    res.json(songs);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /songs/stats - Library statistics
router.get('/stats', async (req, res) => {
  try {
    const total = await Song.countDocuments();
    const recentlyAdded = await Song.find().sort({ createdAt: -1 }).limit(5);
    const genres = await Song.distinct('genre');
    const artists = await Song.distinct('artist');
    res.json({
      total,
      genres: genres.filter(Boolean),
      artistCount: artists.length,
      recentlyAdded,
    });
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /songs/:id - Get song by id
router.get('/:id', async (req, res) => {
  try {
    const song = await Song.findById(req.params.id);
    if (!song) return res.status(404).json({ message: 'Song not found' });
    res.json(song);
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /songs/add - Add a single song by link
router.post('/add', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { title, artist, file_url, cover_image, album, genre, duration } = req.body;

    if (!title || !artist || !file_url) {
      return res.status(400).json({
        message: 'Missing required fields: title, artist, and file_url are required.',
      });
    }

    const song = new Song({
      title,
      artist,
      file_url,
      cover_image: cover_image || `https://picsum.photos/seed/${encodeURIComponent(title)}/400/400`,
      album: album || 'Unknown Album',
      genre: genre || null,
      duration: duration || 0,
      source: 'link',
    });

    await song.save();
    res.status(201).json(song);
  } catch (error) {
    res.status(500).json({ message: 'Failed to add song', error: error.message });
  }
});

// POST /songs/add-bulk - Add multiple songs at once
router.post('/add-bulk', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { songs } = req.body;

    if (!Array.isArray(songs) || songs.length === 0) {
      return res.status(400).json({ message: 'Provide a non-empty array of songs.' });
    }

    const validSongs = [];
    const errors = [];

    songs.forEach((s, index) => {
      if (!s.title || !s.artist || !s.file_url) {
        errors.push({ index, message: 'Missing title, artist, or file_url' });
      } else {
        validSongs.push({
          title: s.title,
          artist: s.artist,
          file_url: s.file_url,
          cover_image: s.cover_image || `https://picsum.photos/seed/${encodeURIComponent(s.title)}/400/400`,
          album: s.album || 'Unknown Album',
          genre: s.genre || null,
          duration: s.duration || 0,
          source: 'bulk-import',
        });
      }
    });

    let inserted = [];
    if (validSongs.length > 0) {
      inserted = await Song.insertMany(validSongs);
    }

    res.status(201).json({
      added: inserted.length,
      errors: errors.length,
      errorDetails: errors,
      total: await Song.countDocuments(),
    });
  } catch (error) {
    res.status(500).json({ message: 'Bulk import failed', error: error.message });
  }
});

// DELETE /songs/:id - Delete a song
router.delete('/:id', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const song = await Song.findByIdAndDelete(req.params.id);
    if (!song) return res.status(404).json({ message: 'Song not found' });
    res.json({ message: 'Song deleted', id: req.params.id });
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
