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
app.use("/user", require("./routes/user"));
app.use("/recommendations", require("./routes/recommendations"));

app.get("/", (req, res) => {
  res.send("Shaurya Music App API is running...");
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});
