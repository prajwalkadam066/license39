<?php
/**
 * Simple Email Service using PHP mail() function
 * No SMTP, No SendGrid, No external services required
 * Sends emails to both client and admin automatically
 */

class SimpleMailService {
    private $db;
    private $admin_email = 'accounts@cybaemtech.com';
    private $from_email = 'noreply@cybaemtech.com';
    private $from_name = 'Cybaem Tech License Management';
    
    public function __construct() {
        $host = getenv('MYSQL_HOST') ?: '82.25.105.94';
        $dbname = getenv('MYSQL_DATABASE') ?: 'cybaemtechnet_LMS_Project';
        $username = getenv('MYSQL_USER') ?: 'cybaemtechnet_LMS_Project';
        $password = getenv('MYSQL_PASSWORD') ?: '';

        try {
            $this->db = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $username, $password, [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]);
        } catch (PDOException $e) {
            error_log("Database connection failed: " . $e->getMessage());
            throw new Exception("Database connection failed");
        }
    }
    
    /**
     * Send email using PHP's mail() function
     */
    public function sendEmail($to, $subject, $htmlBody, $ccAdmin = true) {
        // Email headers
        $headers = "MIME-Version: 1.0" . "\r\n";
        $headers .= "Content-type: text/html; charset=UTF-8" . "\r\n";
        $headers .= "From: {$this->from_name} <{$this->from_email}>" . "\r\n";
        $headers .= "Reply-To: {$this->admin_email}" . "\r\n";
        
        // Add admin as CC if enabled
        if ($ccAdmin) {
            $headers .= "Cc: {$this->admin_email}" . "\r\n";
        }
        
        $headers .= "X-Mailer: PHP/" . phpversion() . "\r\n";
        
        // Send email
        $success = mail($to, $subject, $htmlBody, $headers);
        
        if ($success) {
            error_log("Email sent successfully to: $to" . ($ccAdmin ? " (CC: {$this->admin_email})" : ""));
            return true;
        } else {
            error_log("Failed to send email to: $to");
            return false;
        }
    }
    
    /**
     * Send notification email for license expiration
     */
    public function sendLicenseNotification($license, $notificationType, $daysRemaining) {
        $subject = $this->generateSubject($license, $notificationType, $daysRemaining);
        $htmlBody = $this->generateHtmlBody($license, $notificationType, $daysRemaining);
        
        // Send to client
        $clientEmail = $license['client_email'] ?? null;
        $sent = false;
        
        if ($clientEmail && filter_var($clientEmail, FILTER_VALIDATE_EMAIL)) {
            $sent = $this->sendEmail($clientEmail, $subject, $htmlBody, true);
        }
        
        // Also send directly to admin as primary recipient if client email not available
        if (!$clientEmail) {
            $sent = $this->sendEmail($this->admin_email, $subject, $htmlBody, false);
        }
        
        // Log notification in database
        if ($sent) {
            $this->logNotification($license, $notificationType, $subject, 'sent');
        } else {
            $this->logNotification($license, $notificationType, $subject, 'failed');
        }
        
        return $sent;
    }
    
    /**
     * Generate email subject
     */
    private function generateSubject($license, $type, $days) {
        $toolName = $license['tool_name'] ?? 'License';
        
        if ($days == 0) {
            return "URGENT: {$toolName} License Expires TODAY!";
        } elseif ($days == 1) {
            return "URGENT: {$toolName} License Expires TOMORROW!";
        } elseif ($days < 0) {
            return "EXPIRED: {$toolName} License Has Expired";
        } else {
            return "REMINDER: {$toolName} License Expires in {$days} Days";
        }
    }
    
    /**
     * Generate HTML email body
     */
    private function generateHtmlBody($license, $type, $days) {
        $toolName = htmlspecialchars($license['tool_name'] ?? 'N/A');
        $vendor = htmlspecialchars($license['vendor'] ?? 'N/A');
        $serialNo = htmlspecialchars($license['serial_no'] ?? 'N/A');
        $expirationDate = date('d M Y', strtotime($license['expiration_date']));
        $clientName = htmlspecialchars($license['client_name'] ?? 'N/A');
        $quantity = $license['quantity'] ?? 1;
        $cost = $license['total_cost'] ?? 0;
        $currency = $license['currency_code'] ?? 'INR';
        
        // Determine urgency level
        $urgencyClass = 'normal';
        $urgencyText = 'Reminder';
        $urgencyColor = '#3b82f6';
        
        if ($days <= 0) {
            $urgencyClass = 'critical';
            $urgencyText = 'EXPIRED';
            $urgencyColor = '#dc2626';
        } elseif ($days <= 7) {
            $urgencyClass = 'high';
            $urgencyText = 'URGENT';
            $urgencyColor = '#ea580c';
        } elseif ($days <= 15) {
            $urgencyClass = 'medium';
            $urgencyText = 'Important';
            $urgencyColor = '#f59e0b';
        }
        
        $html = "
<!DOCTYPE html>
<html>
<head>
    <meta charset='UTF-8'>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: {$urgencyColor}; color: white; padding: 20px; text-align: center; border-radius: 5px 5px 0 0; }
        .content { background: #f9fafb; padding: 30px; border: 1px solid #e5e7eb; }
        .info-box { background: white; padding: 20px; margin: 20px 0; border-left: 4px solid {$urgencyColor}; }
        .info-row { padding: 10px 0; border-bottom: 1px solid #e5e7eb; }
        .info-row:last-child { border-bottom: none; }
        .label { font-weight: bold; color: #6b7280; }
        .value { color: #111827; }
        .footer { background: #111827; color: #9ca3af; padding: 20px; text-align: center; font-size: 12px; border-radius: 0 0 5px 5px; }
        .action-needed { background: #fef3c7; border: 2px solid #f59e0b; padding: 15px; margin: 20px 0; border-radius: 5px; text-align: center; font-weight: bold; }
    </style>
</head>
<body>
    <div class='container'>
        <div class='header'>
            <h1>{$urgencyText}: LICENSE EXPIRATION NOTICE</h1>
        </div>
        <div class='content'>
            <h2 style='color: {$urgencyColor}; margin-top: 0;'>License Expiration Alert</h2>
            ";
            
        if ($days == 0) {
            $html .= "<div class='action-needed'>This license EXPIRES TODAY! Immediate action required.</div>";
        } elseif ($days == 1) {
            $html .= "<div class='action-needed'>This license EXPIRES TOMORROW! Please renew immediately.</div>";
        } elseif ($days < 0) {
            $daysExpired = abs($days);
            $html .= "<div class='action-needed'>This license EXPIRED {$daysExpired} day(s) ago!</div>";
        } else {
            $html .= "<p>This is a reminder that the following license will expire in <strong style='color: {$urgencyColor};'>{$days} days</strong>.</p>";
        }
        
        $html .= "
            <div class='info-box'>
                <div class='info-row'>
                    <span class='label'>Software/Tool:</span>
                    <span class='value'>{$toolName}</span>
                </div>
                <div class='info-row'>
                    <span class='label'>Vendor:</span>
                    <span class='value'>{$vendor}</span>
                </div>
                <div class='info-row'>
                    <span class='label'>Client:</span>
                    <span class='value'>{$clientName}</span>
                </div>
                <div class='info-row'>
                    <span class='label'>Serial Number:</span>
                    <span class='value'>{$serialNo}</span>
                </div>
                <div class='info-row'>
                    <span class='label'>Quantity:</span>
                    <span class='value'>{$quantity} license(s)</span>
                </div>
                <div class='info-row'>
                    <span class='label'>Total Cost:</span>
                    <span class='value'>{$currency} " . number_format($cost, 2) . "</span>
                </div>
                <div class='info-row'>
                    <span class='label'>Expiration Date:</span>
                    <span class='value' style='color: {$urgencyColor}; font-weight: bold;'>{$expirationDate}</span>
                </div>
            </div>
            
            <h3>Action Required:</h3>
            <ul>
                <li>Review the license details above</li>
                <li>Contact the vendor for renewal options</li>
                <li>Update budget allocations if needed</li>
                <li>Inform relevant stakeholders</li>
            </ul>
            
            <p style='margin-top: 20px;'><strong>Note:</strong> This is an automated notification from your License Management System.</p>
        </div>
        <div class='footer'>
            <p>&copy; " . date('Y') . " Cybaem Tech License Management System</p>
            <p>This email was sent to both the client contact and admin ({$this->admin_email})</p>
            <p>For support, contact: {$this->admin_email}</p>
        </div>
    </div>
</body>
</html>";
        
        return $html;
    }
    
    /**
     * Log notification to database
     */
    private function logNotification($license, $type, $subject, $status) {
        try {
            // Ensure email_notifications table exists
            $this->createEmailNotificationsTable();
            
            $stmt = $this->db->prepare("
                INSERT INTO email_notifications 
                (license_id, notification_type, email_status, email_subject, email_sent_at, client_email, admin_email)
                VALUES (?, ?, ?, ?, NOW(), ?, ?)
            ");
            
            $stmt->execute([
                $license['id'] ?? null,
                $type,
                $status,
                $subject,
                $license['client_email'] ?? null,
                $this->admin_email
            ]);
            
        } catch (PDOException $e) {
            error_log("Failed to log notification: " . $e->getMessage());
        }
    }
    
    /**
     * Create email_notifications table if not exists
     */
    private function createEmailNotificationsTable() {
        try {
            $this->db->exec("
                CREATE TABLE IF NOT EXISTS email_notifications (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    license_id CHAR(36),
                    notification_type VARCHAR(50),
                    email_status VARCHAR(20),
                    email_subject TEXT,
                    email_sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    client_email VARCHAR(255),
                    admin_email VARCHAR(255),
                    INDEX idx_license_id (license_id),
                    INDEX idx_sent_at (email_sent_at)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            ");
        } catch (PDOException $e) {
            error_log("Table creation error: " . $e->getMessage());
        }
    }
    
    /**
     * Send daily notifications based on settings
     */
    public function sendDailyNotifications() {
        $results = [
            'sent' => 0,
            'failed' => 0,
            'total' => 0,
            'details' => []
        ];
        
        try {
            // Get notification settings
            $settings = $this->getNotificationSettings();
            
            if (!$settings['email_notifications_enabled']) {
                error_log("Email notifications are disabled");
                return $results;
            }
            
            $notificationDays = $settings['notification_days'];
            
            // Get licenses expiring on notification days
            foreach ($notificationDays as $days) {
                $licenses = $this->getLicensesExpiringInDays($days);
                
                foreach ($licenses as $license) {
                    $results['total']++;
                    
                    // Check if notification already sent today
                    if ($this->wasNotificationSentToday($license['id'], $days)) {
                        continue;
                    }
                    
                    $sent = $this->sendLicenseNotification($license, "{$days}_days", $days);
                    
                    if ($sent) {
                        $results['sent']++;
                        $results['details'][] = "{$license['tool_name']} - {$days} days";
                    } else {
                        $results['failed']++;
                    }
                }
            }
            
        } catch (Exception $e) {
            error_log("Error in sendDailyNotifications: " . $e->getMessage());
        }
        
        return $results;
    }
    
    /**
     * Get notification settings from database
     */
    private function getNotificationSettings() {
        try {
            $stmt = $this->db->query("SELECT * FROM notification_settings WHERE user_id = 1 LIMIT 1");
            $settings = $stmt->fetch();
            
            if ($settings) {
                return [
                    'email_notifications_enabled' => (bool)$settings['email_notifications_enabled'],
                    'notification_days' => json_decode($settings['notification_days'] ?? '[45, 30, 15, 7, 5, 1, 0]', true),
                    'notification_time' => $settings['notification_time'] ?? '09:00:00'
                ];
            }
        } catch (PDOException $e) {
            error_log("Error fetching settings: " . $e->getMessage());
        }
        
        // Default settings
        return [
            'email_notifications_enabled' => true,
            'notification_days' => [45, 30, 15, 7, 5, 1, 0],
            'notification_time' => '09:00:00'
        ];
    }
    
    /**
     * Get licenses expiring in specific number of days
     */
    private function getLicensesExpiringInDays($days) {
        try {
            $targetDate = date('Y-m-d', strtotime("+{$days} days"));
            
            $stmt = $this->db->prepare("
                SELECT l.*, c.name as client_name, c.email as client_email
                FROM licenses l
                LEFT JOIN clients c ON l.client_id = c.id
                WHERE DATE(l.expiration_date) = ?
                AND l.expiration_date IS NOT NULL
            ");
            
            $stmt->execute([$targetDate]);
            return $stmt->fetchAll();
            
        } catch (PDOException $e) {
            error_log("Error fetching licenses: " . $e->getMessage());
            return [];
        }
    }
    
    /**
     * Check if notification was already sent today for this license
     */
    private function wasNotificationSentToday($licenseId, $days) {
        try {
            $stmt = $this->db->prepare("
                SELECT COUNT(*) as count 
                FROM email_notifications 
                WHERE license_id = ? 
                AND notification_type = ?
                AND DATE(email_sent_at) = CURDATE()
                AND email_status = 'sent'
            ");
            
            $stmt->execute([$licenseId, "{$days}_days"]);
            $result = $stmt->fetch();
            
            return $result['count'] > 0;
            
        } catch (PDOException $e) {
            return false;
        }
    }
}
?>
