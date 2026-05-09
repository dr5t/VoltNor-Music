require("dotenv").config();
const mongoose = require("mongoose");
const Song = require("./models/Song");
const User = require("./models/User");

const songs = [
  { title: "SoundHelix Song 1", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 372, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3", cover_image: "https://picsum.photos/seed/sh1/400/400" },
  { title: "SoundHelix Song 2", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 425, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3", cover_image: "https://picsum.photos/seed/sh2/400/400" },
  { title: "SoundHelix Song 3", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 344, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3", cover_image: "https://picsum.photos/seed/sh3/400/400" },
  { title: "SoundHelix Song 4", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 398, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3", cover_image: "https://picsum.photos/seed/sh4/400/400" },
  { title: "SoundHelix Song 5", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 310, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3", cover_image: "https://picsum.photos/seed/sh5/400/400" },
  { title: "SoundHelix Song 6", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 287, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3", cover_image: "https://picsum.photos/seed/sh6/400/400" },
  { title: "SoundHelix Song 7", artist: "T. Schürger", album: "SoundHelix", genre: "Electronic", duration: 358, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3", cover_image: "https://picsum.photos/seed/sh7/400/400" },
  { title: "SoundHelix Song 8", artist: "T. Schürger", album: "SoundHelix", genre: "Ambient", duration: 421, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3", cover_image: "https://picsum.photos/seed/sh8/400/400" },
  { title: "SoundHelix Song 9", artist: "T. Schürger", album: "SoundHelix", genre: "Ambient", duration: 266, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3", cover_image: "https://picsum.photos/seed/sh9/400/400" },
  { title: "SoundHelix Song 10", artist: "T. Schürger", album: "SoundHelix", genre: "Ambient", duration: 302, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3", cover_image: "https://picsum.photos/seed/sh10/400/400" },
  { title: "SoundHelix Song 11", artist: "T. Schürger", album: "SoundHelix", genre: "Chill", duration: 315, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-11.mp3", cover_image: "https://picsum.photos/seed/sh11/400/400" },
  { title: "SoundHelix Song 12", artist: "T. Schürger", album: "SoundHelix", genre: "Chill", duration: 340, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-12.mp3", cover_image: "https://picsum.photos/seed/sh12/400/400" },
  { title: "SoundHelix Song 13", artist: "T. Schürger", album: "SoundHelix", genre: "Lo-Fi", duration: 278, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-13.mp3", cover_image: "https://picsum.photos/seed/sh13/400/400" },
  { title: "SoundHelix Song 14", artist: "T. Schürger", album: "SoundHelix", genre: "Lo-Fi", duration: 392, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-14.mp3", cover_image: "https://picsum.photos/seed/sh14/400/400" },
  { title: "SoundHelix Song 15", artist: "T. Schürger", album: "SoundHelix", genre: "Dance", duration: 305, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-15.mp3", cover_image: "https://picsum.photos/seed/sh15/400/400" },
  { title: "SoundHelix Song 16", artist: "T. Schürger", album: "SoundHelix", genre: "Dance", duration: 348, file_url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3", cover_image: "https://picsum.photos/seed/sh16/400/400" },
  { title: "Cinematic Ambient", artist: "Lexin Music", album: "Cinematic Vibes", genre: "Cinematic", duration: 162, file_url: "https://cdn.pixabay.com/audio/2024/11/29/audio_a0869dfa4d.mp3", cover_image: "https://picsum.photos/seed/cine1/400/400" },
  { title: "Lofi Study", artist: "FASSounds", album: "Study Session", genre: "Lo-Fi", duration: 130, file_url: "https://cdn.pixabay.com/audio/2022/05/27/audio_1808fbf07a.mp3", cover_image: "https://picsum.photos/seed/lofi1/400/400" },
  { title: "Abstract Fashion Pop", artist: "QubeSounds", album: "Fashion Forward", genre: "Pop", duration: 128, file_url: "https://cdn.pixabay.com/audio/2023/10/18/audio_3cdab28a4a.mp3", cover_image: "https://picsum.photos/seed/pop1/400/400" },
  { title: "Good Night", artist: "FASSounds", album: "Calm Nights", genre: "Ambient", duration: 146, file_url: "https://cdn.pixabay.com/audio/2022/01/18/audio_d0a13f69d2.mp3", cover_image: "https://picsum.photos/seed/night1/400/400" },
  { title: "Powerful Beat", artist: "Noisefusion", album: "Beat Drop", genre: "Hip-Hop", duration: 120, file_url: "https://cdn.pixabay.com/audio/2024/09/10/audio_6e1b54e6d4.mp3", cover_image: "https://picsum.photos/seed/beat1/400/400" },
  { title: "Energy", artist: "Lexin Music", album: "Power Up", genre: "Rock", duration: 105, file_url: "https://cdn.pixabay.com/audio/2022/10/09/audio_1be39f2f02.mp3", cover_image: "https://picsum.photos/seed/energy1/400/400" },
  { title: "Deep House Vibes", artist: "Muzaproduction", album: "Deep Sessions", genre: "House", duration: 180, file_url: "https://cdn.pixabay.com/audio/2023/08/09/audio_6b9a786a57.mp3", cover_image: "https://picsum.photos/seed/house1/400/400" },
  { title: "Inspiring Cinematic", artist: "SoulProdMusic", album: "Film Scores", genre: "Cinematic", duration: 150, file_url: "https://cdn.pixabay.com/audio/2024/02/14/audio_8e65e3d9c6.mp3", cover_image: "https://picsum.photos/seed/cine2/400/400" },
  { title: "Chill Abstract", artist: "QubeSounds", album: "Abstract Art", genre: "Chill", duration: 115, file_url: "https://cdn.pixabay.com/audio/2023/04/27/audio_10aabc0b67.mp3", cover_image: "https://picsum.photos/seed/chill1/400/400" },
  { title: "Tropical Summer", artist: "Lesfm", album: "Summer Hits", genre: "Tropical", duration: 138, file_url: "https://cdn.pixabay.com/audio/2022/08/03/audio_54ca0ffa52.mp3", cover_image: "https://picsum.photos/seed/trop1/400/400" },
  { title: "Motivational Epic", artist: "SoulProdMusic", album: "Epic Moments", genre: "Cinematic", duration: 165, file_url: "https://cdn.pixabay.com/audio/2024/06/11/audio_0f00b3ef9f.mp3", cover_image: "https://picsum.photos/seed/epic1/400/400" },
  { title: "Jazz Cafe", artist: "Lesfm", album: "Cafe Tunes", genre: "Jazz", duration: 142, file_url: "https://cdn.pixabay.com/audio/2023/07/19/audio_c1b1e13086.mp3", cover_image: "https://picsum.photos/seed/jazz1/400/400" },
  { title: "Acoustic Guitar Folk", artist: "Lesfm", album: "Acoustic Sessions", genre: "Folk", duration: 120, file_url: "https://cdn.pixabay.com/audio/2022/06/07/audio_b9bd4170e4.mp3", cover_image: "https://picsum.photos/seed/folk1/400/400" },
  { title: "Dark Trap Beat", artist: "Noisefusion", album: "Dark Mode", genre: "Trap", duration: 155, file_url: "https://cdn.pixabay.com/audio/2023/09/04/audio_19723e2352.mp3", cover_image: "https://picsum.photos/seed/trap1/400/400" },
  { title: "Happy Ukulele", artist: "Lesfm", album: "Feel Good", genre: "Acoustic", duration: 95, file_url: "https://cdn.pixabay.com/audio/2022/03/15/audio_b686f1a3bf.mp3", cover_image: "https://picsum.photos/seed/uku1/400/400" },
  { title: "Cyberpunk Synthwave", artist: "Muzaproduction", album: "Neon City", genre: "Synthwave", duration: 175, file_url: "https://cdn.pixabay.com/audio/2024/03/18/audio_a53c84b030.mp3", cover_image: "https://picsum.photos/seed/synth1/400/400" },
  { title: "Piano Relaxation", artist: "FASSounds", album: "Peaceful", genre: "Classical", duration: 200, file_url: "https://cdn.pixabay.com/audio/2022/11/22/audio_cbe5c7a8b3.mp3", cover_image: "https://picsum.photos/seed/piano1/400/400" },
  { title: "Upbeat Corporate", artist: "SoulProdMusic", album: "Business", genre: "Corporate", duration: 130, file_url: "https://cdn.pixabay.com/audio/2023/01/16/audio_7e3c2e5050.mp3", cover_image: "https://picsum.photos/seed/corp1/400/400" },
  { title: "Future Bass", artist: "QubeSounds", album: "Future Sounds", genre: "EDM", duration: 168, file_url: "https://cdn.pixabay.com/audio/2023/11/07/audio_cf7c254cc8.mp3", cover_image: "https://picsum.photos/seed/edm1/400/400" },
  { title: "Reggae Sunshine", artist: "Lesfm", album: "Island Life", genre: "Reggae", duration: 145, file_url: "https://cdn.pixabay.com/audio/2022/09/02/audio_dcb58b5ca4.mp3", cover_image: "https://picsum.photos/seed/reggae1/400/400" },
];

const appendMode = process.argv.includes("--append");

async function seedDatabase() {
  try {
    await mongoose.connect(process.env.MONGO_URI || "mongodb://localhost:27017/shaurya");
    console.log("MongoDB connected for seeding...");

    if (!appendMode) {
      await Song.deleteMany({});
      console.log("Cleared existing songs");
    } else {
      console.log("Append mode: keeping existing songs");
    }

    const inserted = await Song.insertMany(songs);
    console.log(`${inserted.length} songs seeded successfully!`);

    const total = await Song.countDocuments();
    console.log(`Total songs in database: ${total}`);

    // Seed users
    const adminExists = await User.findOne({ email: 'admin@shaurya.com' });
    if (!adminExists) {
      await User.create({ name: 'Shaurya Admin', email: 'admin@shaurya.com', password: 'admin123', role: 'admin' });
      console.log('Admin user created: admin@shaurya.com / admin123');
    } else {
      console.log('Admin user already exists');
    }

    const userExists = await User.findOne({ email: 'user@shaurya.com' });
    if (!userExists) {
      await User.create({ name: 'Test User', email: 'user@shaurya.com', password: 'user123', role: 'user' });
      console.log('Test user created: user@shaurya.com / user123');
    } else {
      console.log('Test user already exists');
    }

    mongoose.disconnect();
  } catch (error) {
    console.error("Seeding error:", error);
    process.exit(1);
  }
}

seedDatabase();
