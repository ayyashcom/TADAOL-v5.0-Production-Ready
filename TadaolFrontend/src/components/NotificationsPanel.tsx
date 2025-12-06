import React from 'react';
import { List, ListItem, ListItemText, Alert, AlertTitle, Box, Typography } from '@mui/material';
import { useSelector } from 'react-redux';
import { RootState } from '../store';

export default function NotificationsPanel() {
  const { alerts } = useSelector((state: RootState) => state.notifications);

  if (alerts.length === 0) {
    return (
      <Box>
        <Typography variant="h6" gutterBottom>
          Notifications
        </Typography>
        <Alert severity="info">
          <AlertTitle>System Status</AlertTitle>
          All systems operational - No new notifications
        </Alert>
      </Box>
    );
  }

  return (
    <Box>
      <Typography variant="h6" gutterBottom>
        Notifications ({alerts.length})
      </Typography>
      <List>
        {alerts.map((alert) => (
          <ListItem key={alert.id}>
            <Alert severity={alert.type.toLowerCase() as any} sx={{ width: '100%' }}>
              <AlertTitle>{alert.type}</AlertTitle>
              {alert.message}
              <Typography variant="caption" display="block">
                {new Date(alert.timestamp).toLocaleString()}
              </Typography>
            </Alert>
          </ListItem>
        ))}
      </List>
    </Box>
  );
}
