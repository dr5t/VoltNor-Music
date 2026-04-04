require("dotenv").config();
const mongoose = require("mongoose");
const Song = require("./models/Song");

const dummySongs = [
  {
    title: "SoundHelix Song 1",
    artist: "T. Schürger",
    album: "SoundHelix",
    duration: 372,
    file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
    cover_image: "https://picsum.photos/seed/song1/400/400",
  },
  {
    title: "SoundHelix Song 2",
    artist: "T. Schürger",
    album: "SoundHelix",
    duration: 425,
    file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
    cover_image: "https://picsum.photos/seed/song2/400/400",
  },
  {
    title: "SoundHelix Song 3",
    artist: "T. Schürger",
    album: "SoundHelix",
    duration: 344,
    file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
    cover_image: "https://picsum.photos/seed/song3/400/400",
  },
];

async function seedDatabase() {
  try {
    await mongoose.connect(process.env.MONGO_URI || "mongodb://localhost:27017/shaurya");
    console.log("MongoDB connected for seeding...");

    await Song.deleteMany({});
    console.log("Cleared existing songs");

    await Song.insertMany(dummySongs);
    console.log("Dummy songs seeded successfully!");

    mongoose.disconnect();
  } catch (error) {
    console.error("Seeding error:", error);
    process.exit(1);
  }
}

seedDatabase();
