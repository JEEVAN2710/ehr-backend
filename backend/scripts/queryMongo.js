import mongoose from 'mongoose';
import dotenv from 'dotenv';
import path from 'path';

dotenv.config({ path: 'e:/EHR/.env' });

async function queryDB() {
  try {
    await mongoose.connect(process.env.MONGO_URI);
    const db = mongoose.connection.db;
    
    console.log('--- RECENT USERS ---');
    const users = await db.collection('users').find().sort({createdAt: -1}).limit(5).toArray();
    users.forEach(u => console.log(`User ID: ${u._id}, Email: ${u.email}, Role: ${u.role}, Name: ${u.firstName} ${u.lastName}`));
    
    console.log('\n--- TARGET RECORD ---');
    const record = await db.collection('medicalrecords').findOne({_id: new mongoose.Types.ObjectId('69bfc61972c8a8e85c55c8b4')});
    if (record) {
      console.log(`Record ID: ${record._id}`);
      console.log(`Patient ID: ${record.patientId}`);
      console.log(`Created By: ${record.createdBy}`);
    } else {
      console.log('Record not found.');
    }
  } catch (err) {
    console.error(err);
  } finally {
    process.exit(0);
  }
}

queryDB();
