import mongoose from 'mongoose';
import dotenv from 'dotenv';
import fs from 'fs';

dotenv.config({ path: 'e:/EHR/.env' });

async function queryDB() {
  try {
    await mongoose.connect(process.env.MONGO_URI);
    const db = mongoose.connection.db;
    
    const user = await db.collection('users').findOne({email: 'gamingjeevan2710@gmail.com'});
    
    fs.writeFileSync('e:/EHR/output2.json', JSON.stringify({ user }, null, 2));
  } catch (err) {
    console.error(err);
  } finally {
    process.exit(0);
  }
}

queryDB();
