# Simple Email System Setup Guide

## ✅ Setup Complete!

Your License Management System now has a **simple email notification system** using PHP's built-in `mail()` function.

## Features

### ✨ What's Included

1. **Simple PHP mail() function** - No SMTP, SendGrid, or external services needed
2. **Automatic admin CC** - All emails sent to admin (accounts@cybaemtech.com) automatically
3. **Client notifications** - Emails sent to client email addresses
4. **Automatic scheduling** - Sends emails based on configured days before expiration
5. **Works with any domain** - @cybaemtech.com, @gmail.com, @yahoo.com, etc.

## How to Use

### 1. Access Email Settings

- Login to your License Management System
- Click on **"Email"** in the navigation menu
- You'll see the Email Settings page

### 2. Configure Notification Settings

**Enable/Disable Notifications:**
- Toggle the "Email Notifications" switch ON/OFF

**Select Notification Days:**
- Choose when to send notifications (e.g., 45, 30, 15, 7, 5, 1, 0 days before expiration)
- Click on the day buttons to select/deselect
- Multiple days can be selected

**Set Notification Time:**
- Choose what time emails should be sent daily (e.g., 09:00 AM)
- Timezone: Asia/Kolkata

### 3. Test the System

Click **"Send Test Email"** button to:
- Send a test email to accounts@cybaemtech.com
- Verify the email system is working
- Check your inbox for the test message

### 4. Manual Send

Click **"Send Notifications Now"** button to:
- Manually trigger license expiration notifications
- Process all licenses expiring on configured days
- Useful for testing or catching up on missed notifications

## How It Works

### Email Flow

1. **Daily Check**: System checks licenses expiring on configured days
2. **Client Email**: Sends notification to client email address
3. **Admin CC**: Automatically includes accounts@cybaemtech.com as CC
4. **No Client Email?**: If client has no email, admin receives it directly
5. **Logging**: All sent emails are logged in the database

### Email Recipients

- **Primary**: Client email (from client record)
- **CC**: accounts@cybaemtech.com (always)
- **Fallback**: If no client email, admin receives as primary

### Supported Email Domains

The system works with **any email domain**:
- @cybaemtech.com
- @gmail.com
- @yahoo.com
- @outlook.com
- @company.com
- Any other domain!

## Files Created

### PHP Backend Files

1. **api/email/SimpleMailService.php** - Core email service using mail()
2. **api/email/simple_send_notifications.php** - Daily notification script
3. **api/trigger_simple_notifications.php** - API endpoint for React frontend

### React Frontend Files

1. **src/components/SimpleEmailSettings.tsx** - Email settings UI component
2. **Updated src/App.tsx** - Added email settings route
3. **Updated src/components/Navbar.tsx** - Added email menu link

## API Endpoints

### Trigger Notifications
```
GET /api/trigger-simple-notifications
```
Sends all pending notifications for today

### Send Test Email
```
GET /api/trigger-simple-notifications?test=1
```
Sends a test email to accounts@cybaemtech.com

### Get/Save Settings
```
GET /api/notification-settings
POST /api/notification-settings
```
Retrieve or update notification configuration

## Automatic Scheduling

### Option 1: Manual Trigger (Current)
- Use the "Send Notifications Now" button in Email Settings
- Use the API endpoint via URL

### Option 2: Cron Job (Recommended for Production)

Add this to your cron jobs:
```bash
0 9 * * * php /path/to/api/email/simple_send_notifications.php
```
This runs daily at 9:00 AM

Or use a web cron:
```
https://yourdomain.com/api/trigger-simple-notifications
```

### Option 3: Node.js Server Integration

Add to `server/index.ts` for automatic daily checks (we can set this up if needed).

## Email Template

Each notification includes:
- **Urgency Level**: Critical/Urgent/Important/Normal
- **License Details**: Tool name, vendor, serial number
- **Client Information**: Client name and email
- **Expiration Date**: Highlighted with urgency color
- **Action Items**: What needs to be done
- **Branding**: Cybaem Tech branding and contact info

## Database Tables Used

1. **licenses** - License records with expiration dates
2. **clients** - Client information including email addresses
3. **notification_settings** - User notification preferences
4. **email_notifications** - Log of all sent emails

## Troubleshooting

### Emails not sending?

1. Check if PHP mail() is enabled on your server
2. Verify notification settings are enabled
3. Ensure clients have valid email addresses
4. Check server error logs

### Test email not received?

1. Check spam/junk folder
2. Verify accounts@cybaemtech.com is a valid email
3. Check server's email configuration
4. Try sending to a different email address

### No notifications sent?

1. Check if licenses are expiring on selected days
2. Verify email notifications are enabled
3. Check notification_settings table in database
4. Review email_notifications table for logs

## Admin Email

**Default Admin Email:** accounts@cybaemtech.com

This email:
- Receives CC of all client notifications
- Receives direct emails when client has no email
- Can be used for testing

To change admin email, edit:
- `api/email/SimpleMailService.php` - line 15

## Next Steps

1. ✅ Configure your notification preferences
2. ✅ Send a test email
3. ✅ Add client email addresses to your client records
4. ✅ Test with "Send Notifications Now"
5. ⏰ Set up automatic cron job (optional)

## Support

For questions or issues with the email system:
- Contact: accounts@cybaemtech.com
- Check logs in the database: `email_notifications` table

---

**Created:** October 27, 2025
**System:** License Management System
**Email Method:** PHP mail() function
**Admin Contact:** accounts@cybaemtech.com
