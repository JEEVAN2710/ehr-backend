import dotenv from 'dotenv';
import mongoose from 'mongoose';
import { User } from './src/models/User.js';

dotenv.config();

async function seedAdmin() {
  try {
    await mongoose.connect(process.env.MONGO_URI);
    console.log('Connected to MongoDB');

    const collection = mongoose.connection.collection('users');

    // Drop ALL indexes and let Mongoose rebuild them properly
    try {
      await collection.dropIndexes();
      console.log('Dropped all indexes');
    } catch (e) {
      console.log('No indexes to drop');
    }

    // Delete existing admin
    await User.deleteMany({ role: 'admin' });
    console.log('Cleared old admin accounts');

    // Manually create the correct sparse unique index for googleId
    await collection.createIndex({ googleId: 1 }, { unique: true, sparse: true });
    await collection.createIndex({ email: 1 }, { unique: true });
    await collection.createIndex({ phoneNumber: 1 }, { unique: true, sparse: true });
    console.log('Recreated indexes correctly');

    const admin = new User({
      firstName: 'Admin',
      lastName: 'User',
      email: 'admin@medilocker.com',
      password: 'Admin@123',
      role: 'admin',
      phoneNumber: '+919999999999',
      dateOfBirth: new Date('1990-01-01'),
      isActive: true,
      isVerified: true,
    });

    await admin.save();

    // Verify password works
    const savedAdmin = await User.findOne({ email: 'admin@medilocker.com' }).select('+password');
    const passwordMatch = await savedAdmin.matchPassword('Admin@123');
    
    console.log('\n✅ Admin account created!');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log(`  Email:      admin@medilocker.com`);
    console.log(`  Password:   Admin@123`);
    console.log(`  Active:     ${savedAdmin.isActive}`);
    console.log(`  Verified:   ${savedAdmin.isVerified}`);
    console.log(`  Password OK: ${passwordMatch}`);
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    
    process.exit(0);
  } catch (error) {
    console.error('Error:', error.message);
    process.exit(1);
  }
}

seedAdmin();
