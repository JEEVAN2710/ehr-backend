import mongoose from 'mongoose';
import dotenv from 'dotenv';
import fs from 'fs';

dotenv.config({ path: 'e:/EHR/.env' });

async function queryDB() {
  try {
    await mongoose.connect(process.env.MONGO_URI);
    const db = mongoose.connection.db;
    
    const users = await db.collection('users').find().sort({createdAt: -1}).limit(5).toArray();
    const record = await db.collection('medicalrecords').findOne({_id: new mongoose.Types.ObjectId('69bfc61972c8a8e85c55c8b4')});
    
    fs.writeFileSync('e:/EHR/output.json', JSON.stringify({ users, record }, null, 2));
  } catch (err) {
    console.error(err);
  } finally {
    process.exit(0);
  }
}

queryDB();
