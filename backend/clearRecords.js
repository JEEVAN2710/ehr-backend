import mongoose from 'mongoose';
import dotenv from 'dotenv';
import { MedicalRecord } from './src/models/MedicalRecord.js';

// Load environment variables
dotenv.config();

const clearLastRecord = async () => {
  try {
    console.log('Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGO_URI);
    console.log('Connected to MongoDB');

    // Find and delete the single most recently created medical record
    const latestRecord = await MedicalRecord.findOneAndDelete({}, { sort: { createdAt: -1 } });

    if (latestRecord) {
      console.log(`✅ Successfully deleted the MOST RECENT medical record:`);
      console.log(`   ID: ${latestRecord._id}`);
      console.log(`   Title: "${latestRecord.title}"`);
      console.log(`   Created At: ${latestRecord.createdAt}`);
    } else {
      console.log('❌ No records found to delete.');
    }

  } catch (error) {
    console.error('Error deleting record:', error);
  } finally {
    // Disconnect
    await mongoose.disconnect();
    console.log('Disconnected from MongoDB.');
    process.exit(0);
  }
};

clearLastRecord();
