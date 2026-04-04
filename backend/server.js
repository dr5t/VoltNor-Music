require("dotenv").config();
const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Database connection
mongoose
  .connect(process.env.MONGO_URI || "mongodb://localhost:27017/shaurya")
  .then(() => console.log("MongoDB connected successfully"))
  .catch((err) => console.error("MongoDB connection error:", err));

// Routes
app.use("/auth", require("./routes/auth"));
app.use("/songs", require("./routes/songs"));
app.use("/playlist", require("./routes/playlists"));

// POST /like-song/:id - Basic placeholder route for liking a song
app.post("/like-song/:id", async (req, res) => {
  // Ideally this would verify JWT and add to user's liked_songs
  res.json({ message: "Song liked", song_id: req.params.id });
});

app.get("/", (req, res) => {
  res.send("Shaurya Music App API is running...");
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});
