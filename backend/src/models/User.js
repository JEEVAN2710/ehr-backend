import mongoose from 'mongoose';
import bcryptjs from 'bcryptjs';

const userSchema = new mongoose.Schema({
  firstName: {
    type: String,
    required: [true, 'First name is required'],
    trim: true,
  },
  lastName: {
    type: String,
    required: [true, 'Last name is required'],
    trim: true,
  },
  email: {
    type: String,
    required: [true, 'Email is required'],
    unique: true,
    lowercase: true,
    match: [/^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,3})+$/, 'Please provide a valid email'],
  },
  password: {
    type: String,
    required: [true, 'Password is required'],
    minlength: [6, 'Password must be at least 6 characters'],
    select: false,
  },
  role: {
    type: String,
    enum: ['patient', 'doctor', 'labassistant', 'admin'],
    default: 'patient',
  },
  googleId: {
    type: String,
    sparse: true,
    unique: true,
    default: null,
  },
  authProvider: {
    type: String,
    enum: ['local', 'google'],
    default: 'local',
  },
  specialization: {
    type: String,
    default: null,
  },
  licenseNumber: {
    type: String,
    default: null,
  },
  phoneNumber: {
    type: String,
    sparse: true,
    unique: true,
    validate: {
      validator: function (v) {
        // Allow null/empty OR valid phone format (simple check for now)
        return !v || /^\+?[1-9]\d{1,14}$/.test(v);
      },
      message: 'Invalid phone number format'
    }
  },
  dateOfBirth: {
    type: Date,
    default: null,
  },
  profilePhotoUrl: {
    type: String,
    default: null,  // URL to patient's profile photo (for NFC card display)
  },
  isActive: {
    type: Boolean,
    default: true,
  },
  isVerified: {
    type: Boolean,
    default: false,
  },
  createdAt: {
    type: Date,
    default: Date.now,
  },
  updatedAt: {
    type: Date,
    default: Date.now,
  },

  // Patient self-upload grace period (10 days after registration)
  registrationDate: {
    type: Date,
    default: Date.now,
    immutable: true,  // Cannot be changed after creation
  },

  canSelfUpload: {
    type: Boolean,
    default: function () {
      // Only patients can self-upload by default
      return this.role === 'patient';
    }
  },

  selfUploadExpiresAt: {
    type: Date,
    default: function () {
      // Automatically set to 10 days from registration
      return new Date(Date.now() + 10 * 24 * 60 * 60 * 1000);
    }
  }
});

// Virtual property to check if self-upload is still allowed
userSchema.virtual('isSelfUploadActive').get(function () {
  // Only patients can self-upload
  if (this.role !== 'patient') return false;

  // Check if feature is disabled for this user
  if (!this.canSelfUpload) return false;

  // Check if still within 10-day window
  const now = new Date();
  return now < this.selfUploadExpiresAt;
});

// Ensure virtuals are included when converting to JSON
userSchema.set('toJSON', { virtuals: true });
userSchema.set('toObject', { virtuals: true });

userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();

  try {
    const salt = await bcryptjs.genSalt(10);
    this.password = await bcryptjs.hash(this.password, salt);
    next();
  } catch (error) {
    next(error);
  }
});

userSchema.methods.matchPassword = async function (enteredPassword) {
  return await bcryptjs.compare(enteredPassword, this.password);
};

userSchema.methods.toJSON = function () {
  const { password, ...userWithoutPassword } = this.toObject();
  return userWithoutPassword;
};

export const User = mongoose.model('User', userSchema);

export default User;
