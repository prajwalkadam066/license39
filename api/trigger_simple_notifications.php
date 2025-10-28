<?php
/**
 * API Endpoint to Trigger Simple Email Notifications
 * Can be called from React frontend
 */

// Set CORS headers
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');
header('Content-Type: application/json');

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Set timezone
date_default_timezone_set('Asia/Kolkata');

try {
    // Include the simple mail service
    require_once __DIR__ . '/email/SimpleMailService.php';
    
    $startTime = microtime(true);
    
    // Initialize and run email service
    $emailService = new SimpleMailService();
    
    // Check if this is a test email request
    if (isset($_GET['test']) || isset($_POST['test'])) {
        // Send test email
        $testHtml = "
        <html>
        <body style='font-family: Arial, sans-serif; padding: 20px;'>
            <h2 style='color: #3b82f6;'>Test Email from License Management System</h2>
            <p>This is a test email to verify that the simple email system is working correctly.</p>
            <p><strong>Time:</strong> " . date('Y-m-d H:i:s') . "</p>
            <p><strong>Admin Email:</strong> accounts@cybaemtech.com</p>
            <p>If you received this email, the system is configured correctly!</p>
            <hr>
            <p style='font-size: 12px; color: #666;'>
                This email was sent using PHP's mail() function.<br>
                No SMTP or external services required.
            </p>
        </body>
        </html>";
        
        $result = $emailService->sendEmail(
            'accounts@cybaemtech.com',
            'Test Email - License Management System',
            $testHtml,
            false // Don't CC admin to itself
        );
        
        if ($result) {
            echo json_encode([
                'success' => true,
                'message' => 'Test email sent successfully to accounts@cybaemtech.com',
                'timestamp' => date('Y-m-d H:i:s')
            ]);
        } else {
            echo json_encode([
                'success' => false,
                'message' => 'Failed to send test email',
                'timestamp' => date('Y-m-d H:i:s')
            ]);
        }
        exit;
    }
    
    // Send daily notifications
    $results = $emailService->sendDailyNotifications();
    
    $executionTime = round((microtime(true) - $startTime), 2);
    
    // Return success response
    echo json_encode([
        'success' => true,
        'message' => 'Email notifications processed successfully',
        'timestamp' => date('Y-m-d H:i:s'),
        'execution_time' => $executionTime . ' seconds',
        'summary' => [
            'total_processed' => $results['total'],
            'emails_sent' => $results['sent'],
            'emails_failed' => $results['failed'],
            'details' => $results['details']
        ],
        'admin_email' => 'accounts@cybaemtech.com',
        'note' => 'Emails are sent to clients with CC to admin'
    ], JSON_PRETTY_PRINT);
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage(),
        'timestamp' => date('Y-m-d H:i:s')
    ], JSON_PRETTY_PRINT);
}
?>
