# 🔌 Integration Example - Adding Email Form to Your React App

## Quick Integration Steps

### 1. Add Route to Your Router

Edit your router configuration file (usually `src/App.tsx` or similar):

```tsx
import { EmailTest } from './pages/EmailTest';

// In your Routes component:
<Routes>
  {/* Your existing routes */}
  <Route path="/dashboard" element={<Dashboard />} />
  <Route path="/licenses" element={<Licenses />} />
  
  {/* Add this new route */}
  <Route path="/email-test" element={<EmailTest />} />
</Routes>
```

### 2. Add Navigation Link

Add a link to access the email testing page:

```tsx
// In your navigation menu or dashboard:
<Link 
  to="/email-test"
  className="flex items-center gap-2 px-4 py-2 text-gray-700 hover:bg-gray-100 rounded-md"
>
  <Mail className="w-5 h-5" />
  Email Testing
</Link>
```

### 3. Use the Email Service in Your Code

#### Option A: Use the React Component

```tsx
import { EmailForm } from '@/components/EmailForm';

function MyComponent() {
  return (
    <EmailForm 
      defaultTo="client@example.com"
      defaultSubject="License Renewal Reminder"
      defaultMessage="<p>Your license is expiring...</p>"
    />
  );
}
```

#### Option B: Call the API Directly

```typescript
// Send email programmatically
async function sendLicenseReminder(license: any) {
  try {
    const response = await fetch('/api/send_custom_email.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        to: license.client_email,
        subject: `License Expiring: ${license.tool_name}`,
        message: generateEmailHTML(license),
        reply_to: 'accounts@cybaemtech.com',
        cc_admin: true
      })
    });

    const result = await response.json();
    
    if (result.success) {
      console.log('✅ Email sent successfully');
    } else {
      console.error('❌ Email failed:', result.error);
    }
  } catch (error) {
    console.error('Network error:', error);
  }
}

function generateEmailHTML(license: any) {
  return `
    <html>
    <body style="font-family: Arial, sans-serif; padding: 20px;">
      <h2>License Expiration Reminder</h2>
      <p>Dear ${license.client_name},</p>
      <p>Your license for <strong>${license.tool_name}</strong> 
         is expiring on <strong>${license.expiration_date}</strong>.</p>
      <p>Please contact us to renew.</p>
    </body>
    </html>
  `;
}
```

### 4. Integrate with Your Existing License System

```typescript
// In your license management component
import { useState } from 'react';

function LicenseManagement() {
  const [licenses, setLicenses] = useState([]);

  async function sendReminderEmail(license: any) {
    const response = await fetch('/api/send_custom_email.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        to: license.client_email,
        subject: `Renewal Required: ${license.tool_name}`,
        message: createRenewalEmailHTML(license),
        cc_admin: true
      })
    });

    const result = await response.json();
    alert(result.success ? 'Email sent!' : 'Failed to send email');
  }

  return (
    <div>
      {licenses.map(license => (
        <div key={license.id}>
          <h3>{license.tool_name}</h3>
          <button onClick={() => sendReminderEmail(license)}>
            Send Reminder Email
          </button>
        </div>
      ))}
    </div>
  );
}
```

## 📝 Complete Example: License Expiry Notification System

```tsx
// src/hooks/useEmailNotifications.ts
import { useState } from 'react';

export function useEmailNotifications() {
  const [sending, setSending] = useState(false);

  async function sendExpiryNotification(license: any, daysRemaining: number) {
    setSending(true);
    
    try {
      const subject = daysRemaining <= 7
        ? `URGENT: ${license.tool_name} Expiring in ${daysRemaining} Days`
        : `Reminder: ${license.tool_name} Expiring in ${daysRemaining} Days`;

      const message = `
        <!DOCTYPE html>
        <html>
        <body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
          <div style="background-color: #4f46e5; color: white; padding: 20px; text-align: center;">
            <h1 style="margin: 0;">License Expiration Notice</h1>
          </div>
          
          <div style="padding: 30px; background-color: #ffffff;">
            <p style="font-size: 16px; color: #374151;">
              Dear ${license.client_name || 'Valued Customer'},
            </p>
            
            <div style="background-color: ${daysRemaining <= 7 ? '#fee2e2' : '#fef3c7'}; 
                        border-left: 4px solid ${daysRemaining <= 7 ? '#dc2626' : '#f59e0b'}; 
                        padding: 15px; margin: 20px 0;">
              <p style="margin: 0; font-weight: bold; color: ${daysRemaining <= 7 ? '#dc2626' : '#f59e0b'};">
                ${daysRemaining <= 0 ? 'EXPIRED' : `Expiring in ${daysRemaining} Days`}
              </p>
            </div>
            
            <table style="width: 100%; margin: 20px 0; border-collapse: collapse;">
              <tr>
                <td style="padding: 12px; background-color: #f9fafb; border-bottom: 1px solid #e5e7eb;">Tool:</td>
                <td style="padding: 12px; border-bottom: 1px solid #e5e7eb; font-weight: 500;">${license.tool_name}</td>
              </tr>
              <tr>
                <td style="padding: 12px; background-color: #f9fafb; border-bottom: 1px solid #e5e7eb;">Expiry Date:</td>
                <td style="padding: 12px; border-bottom: 1px solid #e5e7eb; font-weight: 500;">${license.expiration_date}</td>
              </tr>
              <tr>
                <td style="padding: 12px; background-color: #f9fafb;">Quantity:</td>
                <td style="padding: 12px; font-weight: 500;">${license.quantity} users</td>
              </tr>
            </table>
            
            <p style="font-size: 16px; color: #374151;">
              Please contact us to renew this license and avoid service interruption.
            </p>
            
            <div style="text-align: center; margin: 30px 0;">
              <a href="mailto:accounts@cybaemtech.com" 
                 style="background-color: #4f46e5; color: white; padding: 14px 28px; 
                        text-decoration: none; border-radius: 6px; display: inline-block;">
                Contact Us to Renew
              </a>
            </div>
          </div>
          
          <div style="background-color: #f9fafb; padding: 20px; text-align: center; border-top: 1px solid #e5e7eb;">
            <p style="margin: 0; color: #6b7280; font-size: 14px;">
              Cybaem Tech License Management
            </p>
            <p style="margin: 10px 0 0; color: #9ca3af; font-size: 12px;">
              Email: <a href="mailto:accounts@cybaemtech.com" style="color: #4f46e5;">accounts@cybaemtech.com</a>
            </p>
          </div>
        </body>
        </html>
      `;

      const response = await fetch('/api/send_custom_email.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          to: license.client_email,
          subject: subject,
          message: message,
          reply_to: 'accounts@cybaemtech.com',
          cc_admin: true
        })
      });

      const result = await response.json();
      return result;
    } finally {
      setSending(false);
    }
  }

  return { sendExpiryNotification, sending };
}
```

## 🎯 Usage in Components

```tsx
// In your License Dashboard
import { useEmailNotifications } from '@/hooks/useEmailNotifications';

function LicenseDashboard() {
  const { sendExpiryNotification, sending } = useEmailNotifications();
  const [licenses, setLicenses] = useState([]);

  const handleSendReminder = async (license: any) => {
    const today = new Date();
    const expiryDate = new Date(license.expiration_date);
    const daysRemaining = Math.ceil(
      (expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24)
    );

    const result = await sendExpiryNotification(license, daysRemaining);
    
    if (result.success) {
      alert('✅ Reminder email sent successfully!');
    } else {
      alert('❌ Failed to send email: ' + result.error);
    }
  };

  return (
    <div>
      {licenses.map(license => (
        <div key={license.id} className="border p-4 rounded-lg mb-4">
          <h3 className="font-bold">{license.tool_name}</h3>
          <p>Expires: {license.expiration_date}</p>
          <button
            onClick={() => handleSendReminder(license)}
            disabled={sending}
            className="mt-2 bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 disabled:bg-gray-400"
          >
            {sending ? 'Sending...' : 'Send Reminder Email'}
          </button>
        </div>
      ))}
    </div>
  );
}
```

## 📚 Additional Features

### Bulk Email Sending

```typescript
async function sendBulkReminders(licenses: any[]) {
  const results = [];
  
  for (const license of licenses) {
    const result = await fetch('/api/send_custom_email.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        to: license.client_email,
        subject: `License Renewal: ${license.tool_name}`,
        message: generateEmailHTML(license),
        cc_admin: false
      })
    });
    
    results.push(await result.json());
    
    // Add delay to avoid rate limiting (recommended)
    await new Promise(resolve => setTimeout(resolve, 1000));
  }
  
  return results;
}
```

### Email Preview

```tsx
function EmailPreview({ license }: { license: any }) {
  const [preview, setPreview] = useState('');

  useEffect(() => {
    const html = generateEmailHTML(license);
    setPreview(html);
  }, [license]);

  return (
    <div className="border rounded-lg p-4">
      <h3 className="font-bold mb-2">Email Preview</h3>
      <iframe
        srcDoc={preview}
        className="w-full h-96 border rounded"
        title="Email Preview"
      />
    </div>
  );
}
```

---

## 🚀 Ready to Use!

Your email system is now ready with:
- ✅ Professional React components
- ✅ Secure PHP backend
- ✅ Anti-spam headers
- ✅ Beautiful email templates
- ✅ Easy integration

Access the test page at: **`https://your-app.repl.co/email-test`**

For detailed documentation, see: **`EMAIL_DELIVERABILITY_GUIDE.md`**
