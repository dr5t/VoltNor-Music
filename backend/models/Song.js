const mongoose = require("mongoose");

const songSchema = new mongoose.Schema({
  title: { type: String, required: true },
  artist: { type: String, required: true },
  album: { type: String },
  duration: { type: Number },
  file_url: { type: String, required: true },
  cover_image: { type: String },
  genre: { type: String },
  source: { type: String, default: "manual" },
  play_count: { type: Number, default: 0 },
}, { timestamps: true });

module.exports = mongoose.model("Song", songSchema);
