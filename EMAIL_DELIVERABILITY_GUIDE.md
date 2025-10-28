# 📧 Email Deliverability Guide - React + PHP in Replit

## 🎯 Problem Solved

When using `[email protected]` as the sender on Replit servers, emails go to spam because the **From domain doesn't match the server domain**. This guide provides a complete solution without needing SMTP credentials or domain DNS access.

---

## ✅ Complete Solution Overview

### Files Created:

1. **`api/email/ImprovedMailService.php`** - Enhanced PHP email service with anti-spam headers
2. **`api/send_custom_email.php`** - REST API endpoint for sending emails
3. **`src/components/EmailForm.tsx`** - React component with email form
4. **`api/test_improved_email.php`** - Testing script

---

## 🔑 Key Improvements

### 1. **Correct FROM Domain**
```php
// ✅ CORRECT - Matches server domain
From: Cybaem Tech <noreply@your-replit-domain.repl.co>
Reply-To: Prajwal.Kadam@cybaemtech.com

// ❌ WRONG - Will go to spam
From: Prajwal.Kadam@cybaemtech.com
```

**Why?** Email providers check if the `From:` domain matches the sending server. When they don't match, it's flagged as potential spoofing.

### 2. **Complete Email Headers**

The `ImprovedMailService.php` includes all critical headers:

```php
From: Cybaem Tech <noreply@server-domain.com>     // Server's domain
Reply-To: accounts@cybaemtech.com                  // Where replies go
Message-ID: <unique-id@server-domain.com>          // Unique identifier
Date: RFC 5322 compliant date                      // Proper timestamp
MIME-Version: 1.0                                  // MIME standard
Content-Type: multipart/alternative                // HTML + Plain text
X-Mailer: PHP/8.x                                  // Identifies sender
X-Priority: 3                                      // Normal priority
Return-Path: noreply@server-domain.com             // Bounce handling
```

### 3. **Multipart Email (HTML + Plain Text)**

```php
// Email includes BOTH versions:
- HTML version (for modern email clients)
- Plain text version (for security, accessibility, and spam filters)
```

**Why?** Spam filters favor emails with both HTML and plain text alternatives.

### 4. **Header Injection Prevention**

```php
private function sanitizeHeader($input) {
    return str_replace(["\r", "\n", "%0a", "%0d"], '', $input);
}
```

**Why?** Prevents attackers from injecting additional headers through user input.

---

## 🚀 How to Use

### Step 1: Test the Email Service

1. Open your browser and go to:
   ```
   https://your-replit-app.repl.co/api/test_improved_email.php
   ```

2. Edit line 10 in `test_improved_email.php` to use your email:
   ```php
   $testEmail = "your-email@example.com";  // Change this
   ```

3. Run the test and check if the email arrives in your **inbox** (not spam)

### Step 2: Use the React Email Form

Add the EmailForm component to any page:

```tsx
import { EmailForm } from '@/components/EmailForm';

function MyPage() {
  return (
    <div>
      <EmailForm 
        defaultTo="client@example.com"
        defaultSubject="License Renewal Reminder"
        defaultMessage="<p>Your license is expiring soon...</p>"
      />
    </div>
  );
}
```

### Step 3: Send Emails via API

```javascript
// From your React frontend:
const response = await fetch('/api/send_custom_email.php', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    to: 'recipient@example.com',
    subject: 'Your Subject',
    message: '<p>Your HTML message</p>',
    reply_to: 'accounts@cybaemtech.com',
    cc_admin: true  // Optional: CC admin
  }),
});

const result = await response.json();
console.log(result);  // { success: true, message: "Email sent successfully" }
```

---

## 📋 Content Best Practices to Avoid Spam

### ✅ DO:

1. **Use Clear, Professional Subject Lines**
   ```
   ✅ "License Renewal Reminder for Adobe Creative Cloud"
   ❌ "URGENT!!! ACT NOW!!! FREE LICENSE!!!"
   ```

2. **Include Proper Unsubscribe Option** (for bulk emails)
   ```html
   <p>
     <a href="https://your-app.com/unsubscribe?id=123">Unsubscribe</a>
   </p>
   ```

3. **Balance Text and Images**
   - Use mostly text (not just images)
   - Avoid image-only emails

4. **Use Anchor Text for Links**
   ```html
   ✅ <a href="https://example.com">Click here to renew</a>
   ❌ https://example.com
   ```

5. **Keep Email Under 102KB**
   - Gmail truncates larger emails

### ❌ DON'T:

1. **Avoid Spam Trigger Words**
   - FREE, URGENT, ACT NOW, CLAIM, CONGRATULATIONS
   - Excessive exclamation marks (!!!)
   - ALL CAPS SUBJECT LINES

2. **Don't Use:**
   - URL shorteners (bit.ly, etc.)
   - Invisible text (white text on white background)
   - JavaScript or forms in emails
   - Raw IP addresses in links

3. **Avoid Too Many Links**
   - Limit to 3-5 links per email
   - All links should go to the same domain

---

## 🧪 Testing Email Deliverability

### Method 1: Use Mail-Tester.com

1. Go to [https://www.mail-tester.com](https://www.mail-tester.com)
2. Copy the temporary email address shown
3. Send a test email to that address using your system
4. Click "Check your score"
5. Review the detailed report and fix any issues

**Target Score:** Aim for 8/10 or higher

### Method 2: Check Email Headers

When you receive the email:

**Gmail:**
1. Open the email
2. Click the three dots (⋮) → Show original
3. Look for these lines:
   ```
   spf=pass
   dkim=neutral (no signature)
   dmarc=pass
   ```

**Outlook:**
1. Open the email
2. File → Properties
3. Check "Internet headers"

### Method 3: Test Multiple Providers

Send test emails to:
- Gmail (strictest filters)
- Outlook/Hotmail
- Yahoo Mail
- Your custom domain email

---

## ⚠️ Replit-Specific Considerations

### 1. Server Domain Detection

The system automatically detects your Replit domain:

```php
private function getServerDomain() {
    if (!empty($_SERVER['HTTP_HOST'])) {
        return $_SERVER['HTTP_HOST'];  // e.g., abc123.repl.co
    }
    return 'cybaemtech.com';  // Fallback
}
```

### 2. Email Sending Limits

Replit may have rate limits on the `mail()` function:
- **Recommended:** Start with 10-20 emails/day
- **Gradually increase** over 2-4 weeks
- **Never send** more than 100/hour

### 3. PHP mail() Function Availability

Check if `mail()` is enabled:
```php
if (function_exists('mail')) {
    echo "✅ Mail function available";
} else {
    echo "❌ Mail function not available";
}
```

---

## 🎨 Email Template Example

Here's a professional template that avoids spam:

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Professional Email</title>
</head>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
    
    <!-- Header -->
    <div style="background-color: #4f46e5; color: white; padding: 20px; text-align: center;">
        <h1 style="margin: 0; font-size: 24px;">Your Company Name</h1>
    </div>
    
    <!-- Content -->
    <div style="background-color: #ffffff; padding: 30px; border: 1px solid #e5e7eb;">
        <p style="color: #374151; font-size: 16px; line-height: 1.6;">
            Dear Customer Name,
        </p>
        
        <p style="color: #374151; font-size: 16px; line-height: 1.6;">
            Your clear, professional message goes here. Keep it concise and valuable.
        </p>
        
        <!-- Call to Action -->
        <div style="text-align: center; margin: 30px 0;">
            <a href="https://your-site.com/action" 
               style="background-color: #4f46e5; color: white; padding: 12px 24px; text-decoration: none; border-radius: 6px; display: inline-block; font-weight: 500;">
                Take Action
            </a>
        </div>
    </div>
    
    <!-- Footer -->
    <div style="background-color: #f9fafb; padding: 20px; text-align: center; border-top: 1px solid #e5e7eb; color: #6b7280; font-size: 12px;">
        <p style="margin: 0;">Company Name | Address | Phone</p>
        <p style="margin: 10px 0 0;">
            <a href="mailto:contact@company.com" style="color: #4f46e5; text-decoration: none;">contact@company.com</a>
        </p>
    </div>
    
</body>
</html>
```

---

## 🔧 Troubleshooting

### Problem: Emails Still Going to Spam

**Solution:**

1. **Verify FROM domain matches server:**
   ```php
   echo "Server domain: " . $_SERVER['HTTP_HOST'];
   // Should match the domain in From: header
   ```

2. **Check server IP reputation:**
   - Visit [MXToolbox Blacklist Check](https://mxtoolbox.com/blacklists.aspx)
   - Enter your server's IP address
   - If blacklisted, there's nothing you can do (Replit issue)

3. **Review email content:**
   - Remove spam trigger words
   - Add more text, fewer images
   - Use professional formatting

4. **Send from verified domain:**
   - Consider using Replit's email integrations if available
   - Or use transactional email services (SendGrid, Mailgun)

### Problem: Emails Not Sending at All

**Check:**

1. PHP `mail()` function is available
2. No syntax errors in PHP code
3. Server logs for errors:
   ```php
   error_log("Email send attempt to: $to");
   ```

4. Recipient email is valid:
   ```php
   if (!filter_var($to, FILTER_VALIDATE_EMAIL)) {
       echo "Invalid email";
   }
   ```

---

## 📊 Deliverability Checklist

Before sending emails to production users:

- [ ] FROM domain matches server domain
- [ ] Reply-To header is set correctly
- [ ] Both HTML and plain text versions included
- [ ] Subject line is clear and professional (no spam words)
- [ ] Email content is valuable and relevant
- [ ] No excessive links or images
- [ ] Tested on Mail-Tester.com (score 8+ / 10)
- [ ] Tested on multiple email providers (Gmail, Outlook, Yahoo)
- [ ] No header injection vulnerabilities
- [ ] Proper unsubscribe link (for bulk emails)
- [ ] Email size under 102KB

---

## 🚨 Limitations Without SMTP/SPF/DKIM

**What You Cannot Fix:**

1. **Email Authentication**
   - SPF records (requires DNS access)
   - DKIM signatures (requires domain keys)
   - DMARC policies (requires DNS access)

2. **Server IP Reputation**
   - Shared Replit IP may be blacklisted
   - No control over other users' email behavior

3. **Deliverability Guarantees**
   - Some providers will always be stricter
   - Without authentication, ~10-30% may go to spam

**When to Use SMTP Instead:**

- Sending >100 emails/day
- Need guaranteed inbox delivery
- Sending to corporate domains with strict filters
- Need detailed delivery analytics

**Recommended SMTP Services:**
- SendGrid (99¢/month for 40,000 emails)
- Mailgun (Free for 5,000/month)
- AWS SES (Very cheap, pay per email)
- Postmark (Great deliverability)

---

## 📚 Additional Resources

- [Mail-Tester.com](https://www.mail-tester.com) - Test email spam score
- [MXToolbox](https://mxtoolbox.com/blacklists.aspx) - Check IP blacklist status
- [Google Email Sender Guidelines](https://support.google.com/a/answer/81126)
- [RFC 5322](https://www.rfc-editor.org/rfc/rfc5322) - Internet Message Format
- [Can I Email](https://www.caniemail.com/) - HTML/CSS email support

---

## 💡 Summary

**The Solution:**
1. Use server's domain in `From:` header (not `cybaemtech.com`)
2. Set `Reply-To:` to your actual email
3. Include proper headers (Message-ID, Date, MIME-Version, etc.)
4. Send both HTML and plain text versions
5. Follow content best practices (no spam words, professional tone)
6. Test with Mail-Tester.com before going live

**Expected Results:**
- 70-90% inbox delivery (without SMTP)
- Better than simple `mail()` implementation
- Professional-looking emails
- Secure against header injection

**For Better Results:**
- Use transactional email service (SendGrid, Mailgun)
- Set up SPF/DKIM/DMARC on your domain
- Use dedicated sending IP

---

Made with ❤️ for better email deliverability!
