<?php

require_once __DIR__ . '/email/ImprovedMailService.php';

echo "<h1>Testing Improved Mail Service</h1>";

try {
    $mailService = new ImprovedMailService();
    
    $testEmail = "your-test-email@example.com";
    
    echo "<h2>Sending test email to: {$testEmail}</h2>";
    
    $htmlMessage = '
    <html>
    <head>
        <title>Test Email</title>
    </head>
    <body style="font-family: Arial, sans-serif; padding: 20px;">
        <h2 style="color: #4f46e5;">Test Email from Replit</h2>
        <p>This is a test email to verify deliverability.</p>
        <p><strong>Key Features:</strong></p>
        <ul>
            <li>Proper email headers</li>
            <li>HTML and plain text versions</li>
            <li>Correct From domain</li>
            <li>Professional formatting</li>
        </ul>
        <p>If you received this in your inbox (not spam), the configuration is working correctly!</p>
        <hr>
        <p style="color: #6b7280; font-size: 12px;">
            Sent from Cybaem Tech License Management System
        </p>
    </body>
    </html>
    ';
    
    $plainText = "Test Email from Replit\n\n" .
                 "This is a test email to verify deliverability.\n\n" .
                 "Key Features:\n" .
                 "- Proper email headers\n" .
                 "- HTML and plain text versions\n" .
                 "- Correct From domain\n" .
                 "- Professional formatting\n\n" .
                 "If you received this in your inbox (not spam), the configuration is working correctly!\n\n" .
                 "Sent from Cybaem Tech License Management System";
    
    $result = $mailService->sendEmail($testEmail, "Test Email - Deliverability Check", $htmlMessage, [
        'reply_to' => 'accounts@cybaemtech.com',
        'cc_admin' => false,
        'is_html' => true,
        'plain_text' => $plainText
    ]);
    
    if ($result) {
        echo "<p style='color: green; font-weight: bold;'>✅ Email sent successfully!</p>";
        echo "<p>Check your inbox (and spam folder) at: {$testEmail}</p>";
        echo "<p><strong>Next steps:</strong></p>";
        echo "<ol>";
        echo "<li>Check if the email arrived in your inbox or spam folder</li>";
        echo "<li>If it's in spam, check the email headers to see why</li>";
        echo "<li>Use <a href='https://www.mail-tester.com' target='_blank'>Mail-Tester.com</a> to score your emails</li>";
        echo "</ol>";
    } else {
        echo "<p style='color: red; font-weight: bold;'>❌ Failed to send email</p>";
        echo "<p>Check the server logs for error details</p>";
    }
    
} catch (Exception $e) {
    echo "<p style='color: red; font-weight: bold;'>Error: " . htmlspecialchars($e->getMessage()) . "</p>";
}

echo "<hr>";
echo "<h2>Server Information</h2>";
echo "<p><strong>Server Domain:</strong> " . ($_SERVER['HTTP_HOST'] ?? $_SERVER['SERVER_NAME'] ?? 'Unknown') . "</p>";
echo "<p><strong>PHP Version:</strong> " . phpversion() . "</p>";
echo "<p><strong>mail() function:</strong> " . (function_exists('mail') ? '✅ Available' : '❌ Not available') . "</p>";
