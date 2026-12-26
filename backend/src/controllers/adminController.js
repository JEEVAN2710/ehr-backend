import { AuditLog } from '../models/AuditLog.js';

export const getSystemLogs = async (req, res) => {
  try {
    // Fetch all logs, populate user info if available, sort newest first
    const logs = await AuditLog.find()
      .populate('userId', 'firstName lastName email')
      .sort({ timestamp: -1 })
      .limit(500); // Limit to last 500 logs to prevent massive payloads

    // Format logs to match what the frontend expects
    const formattedLogs = logs.map(log => {
      let type = 'info';
      if (log.status === 'failure' || log.status === 'unauthorized') type = 'error';
      else if (log.status === 'success') type = 'success';

      let userStr = 'System';
      if (log.userId) {
        userStr = log.userId.firstName ? `${log.userId.firstName} ${log.userId.lastName}` : log.userId.email;
      }

      let details = log.errorMessage || '';
      if (!details) {
        if (log.action === 'login') details = 'Authentication successful';
        else if (log.action === 'file_upload') details = `File uploaded: ${log.fileKey || 'Unknown'}`;
        else if (log.action === 'record_create') details = 'Medical record created';
        else details = `System action: ${log.action}`;
      }

      // Format action to title case (e.g., 'file_upload' -> 'File Upload')
      const actionStr = log.action
        .split('_')
        .map(word => word.charAt(0).toUpperCase() + word.slice(1))
        .join(' ');

      return {
        id: log._id.toString(),
        type,
        action: actionStr,
        user: userStr,
        details,
        timestamp: log.timestamp
      };
    });

    return res.status(200).json({
      success: true,
      message: 'System logs retrieved successfully',
      data: formattedLogs
    });
  } catch (error) {
    console.error('Error fetching system logs:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve system logs',
      error: error.message
    });
  }
};
