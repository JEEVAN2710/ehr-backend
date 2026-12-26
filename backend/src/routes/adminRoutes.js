import express from 'express';
import { getSystemLogs } from '../controllers/adminController.js';
import { authenticateToken } from '../middleware/auth.js';
import { authorizeRoles } from '../middleware/roles.js';

const router = express.Router();

// Apply authentication middleware to all routes
router.use(authenticateToken);

// Apply admin authorization middleware to all routes
router.use(authorizeRoles('admin'));

// Route to fetch system logs for the Admin Dashboard
router.get('/logs', getSystemLogs);

export default router;
