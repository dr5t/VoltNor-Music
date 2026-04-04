const mongoose = require("mongoose");

const songSchema = new mongoose.Schema({
  title: { type: String, required: true },
  artist: { type: String, required: true },
  album: { type: String },
  duration: { type: Number }, // duration in seconds
  file_url: { type: String, required: true },
  cover_image: { type: String },
}, { timestamps: true });

module.exports = mongoose.model("Song", songSchema);
