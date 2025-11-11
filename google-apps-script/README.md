# Google Apps Script Email Service

This directory contains the Google Apps Script code for sending email notifications.

## Setup Instructions

1. Go to [Google Apps Script](https://script.google.com/)
2. Click **New Project**
3. Copy the contents of `Code.gs` and paste it into the script editor
4. Save the project with a meaningful name (e.g., "Cleany Cleany House Email Service")

## Deploy as Web App

1. Click **Deploy** → **New deployment**
2. Click the gear icon (⚙️) next to "Select type" and choose **Web app**
3. Configure the deployment:
   - **Description**: Email notification service for Cleany Cleany House
   - **Execute as**: Me (your Gmail account)
   - **Who has access**: Anyone
4. Click **Deploy**
5. Review and authorize the required permissions:
   - Send email on your behalf
6. Copy the **Web App URL** that appears

## Update Flutter App

After deploying, update the URL in your Flutter app:

1. Open `frontend/lib/services/email_service.dart`
2. Replace `YOUR_GOOGLE_APPS_SCRIPT_URL_HERE` with your Web App URL:

```dart
static const String _scriptUrl = 'https://script.google.com/macros/s/YOUR_DEPLOYMENT_ID/exec';
```

## Email Templates

The script includes two email templates:

### 1. Booking Confirmation
Sent when a user completes a booking and uploads payment receipt.

**Includes:**
- Booking details (date, time, address)
- Cleaner preference
- Total price
- Confirmation message

### 2. Cleaner Assignment
Sent when an admin assigns a cleaner to a booking.

**Includes:**
- Assigned cleaner's name
- Booking details
- Instructions for the customer

## Testing

You can test the email service using Apps Script's built-in testing:

1. In the script editor, click **Run** → **doPost**
2. Or use a tool like Postman to send a POST request to your Web App URL with test data:

```json
{
  "action": "sendBookingConfirmation",
  "to": "test@example.com",
  "bookerName": "Test User",
  "dateTime": "15 Nov 2024",
  "timeSlot": "09:00 - 12:00",
  "address": "Test Address near MFU",
  "cleanerPreference": "Female",
  "totalPrice": "500"
}
```

## Troubleshooting

### Emails not sending
- Check that you've authorized the script to send emails
- Verify the Web App URL is correct in your Flutter app
- Check Apps Script execution logs: **View** → **Executions**

### Permission denied errors
- Re-deploy the web app
- Make sure "Execute as" is set to "Me"
- Ensure you've granted all required permissions

## Security Notes

- The Web App is set to "Anyone" can access, but it only sends predefined email templates
- No sensitive data is stored in the script
- Emails are sent from your Gmail account
- Consider implementing rate limiting in production

## Customization

You can customize the email templates by editing the `htmlBody` variable in each function. The templates use inline CSS for compatibility with email clients.
