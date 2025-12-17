# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Seed data is intended for local development/demo environments only.
seed_now = Time.current

admin = User.find_or_create_by!(email: "admin@example.com") do |u|
  # Development/demo password only.
  u.password = "password123"
  u.role = "admin"
end

agent1 = User.find_or_create_by!(email: "agent.jane@example.com") do |u|
  u.password = "password123"
  u.role = "agent"
  u.availability_status = "online"
end

agent2 = User.find_or_create_by!(email: "agent.mike@example.com") do |u|
  u.password = "password123"
  u.role = "agent"
  u.availability_status = "online"
end

agent3 = User.find_or_create_by!(email: "agent.sarah@example.com") do |u|
  u.password = "password123"
  u.role = "agent"
  u.availability_status = "away"
end

user1 = User.find_or_create_by!(email: "john.doe@example.com") do |u|
  u.password = "password123"
  u.role = "end_user"
end

user2 = User.find_or_create_by!(email: "sarah.connor@example.com") do |u|
  u.password = "password123"
  u.role = "end_user"
end

user3 = User.find_or_create_by!(email: "liam.murphy@example.com") do |u|
  u.password = "password123"
  u.role = "end_user"
end

user4 = User.find_or_create_by!(email: "emma.watson@example.com") do |u|
  u.password = "password123"
  u.role = "end_user"
end

user5 = User.find_or_create_by!(email: "david.chen@example.com") do |u|
  u.password = "password123"
  u.role = "end_user"
end

user6 = User.find_or_create_by!(email: "maria.garcia@example.com") do |u|
  u.password = "password123"
  u.role = "end_user"
end

# === Create Tickets ===

ticket1 = Ticket.find_or_create_by!(
  title: "Unable to log in",
  user: user1
) do |t|
  t.description = "I forgot my password and cannot access my account. I've tried the reset link but it's not working."
  t.status = :resolved
  t.priority = :high
  t.assigned_agent = agent1
end

ticket2 = Ticket.find_or_create_by!(
  title: "Payment not processing",
  user: user2
) do |t|
  t.description = "Tried multiple credit cards but payment keeps failing with error code 500. Need urgent help!"
  t.status = :resolved
  t.priority = :urgent
  t.assigned_agent = agent2
end

ticket3 = Ticket.find_or_create_by!(
  title: "Feature request: Dark mode",
  user: user3
) do |t|
  t.description = "A dark theme would make the dashboard easier on my eyes during night work."
  t.status = :open
  t.priority = :low
end

ticket4 = Ticket.find_or_create_by!(
  title: "App crashes when uploading file",
  user: user1
) do |t|
  t.description = "Uploading a PDF larger than 5MB causes the app to freeze and crash. Browser: Chrome 120."
  t.status = :resolved
  t.priority = :high
  t.assigned_agent = agent1
end

ticket5 = Ticket.find_or_create_by!(
  title: "Email notifications not received",
  user: user2
) do |t|
  t.description = "I am not getting any ticket update emails. Checked spam folder already."
  t.status = :resolved
  t.priority = :medium
  t.assigned_agent = agent3
end

ticket6 = Ticket.find_or_create_by!(
  title: "Incorrect billing amount",
  user: user3
) do |t|
  t.description = "My subscription was overcharged this month. Expected $29.99 but was charged $59.99."
  t.status = :in_progress
  t.priority = :urgent
  t.assigned_agent = agent2
end

ticket7 = Ticket.find_or_create_by!(
  title: "Slow performance on dashboard",
  user: user4
) do |t|
  t.description = "Pages take 5–10 seconds to load, especially the main dashboard. Internet connection is fine."
  t.status = :open
  t.priority = :medium
end

ticket8 = Ticket.find_or_create_by!(
  title: "Cannot delete old tickets",
  user: user5
) do |t|
  t.description = "Getting an error when trying to delete resolved tickets from my account."
  t.status = :in_progress
  t.priority = :low
  t.assigned_agent = agent1
end

ticket9 = Ticket.find_or_create_by!(
  title: "Mobile app not syncing",
  user: user6
) do |t|
  t.description = "Changes made on mobile app don't appear on web version and vice versa."
  t.status = :resolved
  t.priority = :high
  t.assigned_agent = agent3
end

ticket10 = Ticket.find_or_create_by!(
  title: "Two-factor authentication issues",
  user: user4
) do |t|
  t.description = "Not receiving 2FA codes via SMS. Need to access my account urgently."
  t.status = :resolved
  t.priority = :urgent
  t.assigned_agent = agent2
end

ticket11 = Ticket.find_or_create_by!(
  title: "Export data feature not working",
  user: user5
) do |t|
  t.description = "When I click 'Export to CSV', nothing happens. No download starts."
  t.status = :open
  t.priority = :medium
end

ticket12 = Ticket.find_or_create_by!(
  title: "Profile picture upload fails",
  user: user6
) do |t|
  t.description = "Cannot upload profile picture. Tried JPG and PNG formats, both under 2MB."
  t.status = :in_progress
  t.priority = :low
  t.assigned_agent = agent1
end

# === Create Wikis ===

wiki1 = Wiki.find_or_create_by!(
  title: "How to Reset Your Password",
  author: agent1
) do |w|
  w.content = "If you've forgotten your password, follow these steps:

1. Go to the login page
2. Click 'Forgot Password?' link
3. Enter your registered email address
4. Check your email for the reset link (check spam folder if not in inbox)
5. Click the link and create a new password
6. Password must be at least 8 characters long

If you don't receive the email within 5 minutes, contact support."
  w.ticket = ticket1
  w.original_title = "Unable to log in"
  w.original_description = "User forgot password and cannot access account. Reset link not working."
end

wiki2 = Wiki.find_or_create_by!(
  title: "Troubleshooting Payment Processing Errors",
  author: agent2
) do |w|
  w.content = "If you're experiencing payment processing issues:

**Common Solutions:**
1. Verify card details are entered correctly
2. Ensure sufficient funds are available
3. Check if your card supports international transactions
4. Try a different payment method
5. Clear browser cache and cookies
6. Disable browser extensions temporarily

**Error Code 500:**
This usually indicates a temporary server issue. Wait 15 minutes and try again.

**Still Having Issues?**
Contact your bank to ensure they're not blocking the transaction, then reach out to our support team with your transaction ID."
  w.ticket = ticket2
  w.original_title = "Payment not processing"
  w.original_description = "Multiple credit cards failing with error code 500."
end

wiki3 = Wiki.find_or_create_by!(
  title: "File Upload Size Limits and Best Practices",
  author: agent1
) do |w|
  w.content = "**File Upload Guidelines:**

**Size Limits:**
- Maximum file size: 10MB per file
- Supported formats: PDF, DOC, DOCX, JPG, PNG, GIF

**If Upload Fails:**
1. Check file size - compress large files before uploading
2. Ensure file format is supported
3. Try a different browser (Chrome or Firefox recommended)
4. Disable browser extensions
5. Check your internet connection stability

**Tips for Large Files:**
- Use file compression tools to reduce size
- Split large documents into smaller parts
- Consider using cloud storage links instead

**Browser Compatibility:**
Best performance on Chrome 100+, Firefox 95+, Safari 15+, Edge 100+"
  w.ticket = ticket4
  w.original_title = "App crashes when uploading file"
  w.original_description = "PDF uploads larger than 5MB cause browser freeze and crash."
end

wiki4 = Wiki.find_or_create_by!(
  title: "Email Notification Settings",
  author: agent3
) do |w|
  w.content = "**Not Receiving Email Notifications?**

**Check These Settings:**

1. **Email Preferences:**
   - Go to Account Settings > Notifications
   - Ensure email notifications are enabled
   - Verify your email address is correct

2. **Email Filters:**
   - Check spam/junk folder
   - Add noreply@ticketingsystem.com to contacts
   - Check email provider's filtering rules

3. **Common Issues:**
   - Corporate email filters may block automated emails
   - Gmail users: check Promotions and Updates tabs
   - Outlook users: check Clutter folder

4. **Whitelist Our Domain:**
   Add @ticketingsystem.com to your safe senders list

**Still Not Working?**
Contact IT support to whitelist our email domain on your organization's email server."
  w.ticket = ticket5
  w.original_title = "Email notifications not received"
  w.original_description = "User not receiving ticket update emails. Spam folder checked."
end

wiki5 = Wiki.find_or_create_by!(
  title: "Mobile App Sync Issues - Troubleshooting Guide",
  author: agent3
) do |w|
  w.content = "**Sync Problems Between Mobile and Web?**

**Quick Fixes:**

1. **Force Sync:**
   - Pull down on the main screen to refresh
   - Or go to Settings > Sync Now

2. **Check Connection:**
   - Ensure stable internet connection
   - Try switching between WiFi and mobile data

3. **Update the App:**
   - Check app store for latest version
   - Install any pending updates

4. **Clear App Cache:**
   - iOS: Settings > General > iPhone Storage > App > Offload App
   - Android: Settings > Apps > Ticketing System > Clear Cache

5. **Logout and Login:**
   - Sign out from mobile app
   - Close app completely
   - Reopen and sign in again

**Data Sync Delay:**
Normal sync time is 1-2 minutes. If longer, try the steps above.

**Last Resort:**
Uninstall and reinstall the mobile app (your data is safe on our servers)."
  w.ticket = ticket9
  w.original_title = "Mobile app not syncing"
  w.original_description = "Changes on mobile don't appear on web and vice versa."
end

wiki6 = Wiki.find_or_create_by!(
  title: "Two-Factor Authentication (2FA) Setup and Troubleshooting",
  author: agent2
) do |w|
  w.content = "**2FA Not Working?**

**Common Issues:**

1. **Not Receiving SMS Codes:**
   - Check phone signal strength
   - Verify phone number is correct in settings
   - SMS may take up to 2 minutes to arrive
   - Try 'Resend Code' option

2. **Alternative Methods:**
   - Use authenticator app (Google Authenticator, Authy)
   - Request backup codes and store them safely
   - Use email verification as backup

3. **Authenticator App Issues:**
   - Ensure device time is set to automatic
   - Rescan QR code if codes don't work
   - Check app is updated to latest version

4. **Lost Access to 2FA Device:**
   - Use backup codes if you saved them
   - Contact support with account verification details
   - We'll help you regain access securely

**Best Practice:**
Always save backup codes when setting up 2FA!"
  w.ticket = ticket10
  w.original_title = "Two-factor authentication issues"
  w.original_description = "Not receiving 2FA codes via SMS. Urgent access needed."
end

wiki7 = Wiki.find_or_create_by!(
  title: "System Performance Optimization Tips",
  author: agent1
) do |w|
  w.content = "**Experiencing Slow Performance?**

**Browser Optimization:**

1. **Clear Browser Data:**
   - Clear cache and cookies (last 7 days)
   - Close unnecessary tabs
   - Restart browser

2. **Browser Extensions:**
   - Disable ad blockers temporarily
   - Turn off VPN if not needed
   - Remove unused extensions

3. **Hardware Considerations:**
   - Close other applications
   - Check available RAM (4GB minimum recommended)
   - Ensure adequate disk space

4. **Network Issues:**
   - Test internet speed (minimum 5 Mbps recommended)
   - Use wired connection if possible
   - Restart router if needed

5. **Browser Recommendations:**
   - Chrome 100+ (best performance)
   - Firefox 95+
   - Edge 100+
   - Keep browser updated

**Still Slow?**
Report to support with browser version, OS, and internet speed test results."
  w.original_title = "Slow performance on dashboard"
  w.original_description = "Pages take 5-10 seconds to load. Internet connection is fine."
end

wiki8 = Wiki.find_or_create_by!(
  title: "Account Security Best Practices",
  author: agent2
) do |w|
  w.content = "**Keep Your Account Secure:**

**Password Guidelines:**
- Use at least 12 characters
- Mix uppercase, lowercase, numbers, and symbols
- Don't reuse passwords from other sites
- Change password every 90 days
- Never share your password

**Enable Two-Factor Authentication:**
- Adds extra layer of security
- Use authenticator app for best security
- Save backup codes in secure location

**Recognize Phishing Attempts:**
- We never ask for passwords via email
- Check sender email address carefully
- Don't click suspicious links
- Report phishing to security@ticketingsystem.com

**Session Security:**
- Always logout on shared computers
- Don't save passwords on public devices
- Use private/incognito mode on public WiFi

**Monitor Account Activity:**
- Review login history regularly
- Report suspicious activity immediately
- Update contact information to stay informed"
end

# === Create Comments (Conversations) ===

# Ticket 1: Unable to log in (RESOLVED)
Comment.find_or_create_by!(
  ticket: ticket1,
  user: user1,
  body: "I've been trying for the past hour and the reset link just takes me to a blank page. This is really frustrating!",
  internal: false,
  created_at: seed_now - 3.days
)

Comment.find_or_create_by!(
  ticket: ticket1,
  user: agent1,
  body: "Hi John, I'm sorry to hear about this issue. Let me look into your account right away.",
  internal: false,
  created_at: 3.days.ago + 15.minutes
)

Comment.find_or_create_by!(
  ticket: ticket1,
  user: agent1,
  body: "Internal note: User's email was marked as bounced in the system. Need to clear the bounce flag before sending reset link.",
  internal: true,
  created_at: 3.days.ago + 20.minutes
)

Comment.find_or_create_by!(
  ticket: ticket1,
  user: agent1,
  body: "I've fixed the issue on our end. Please try the password reset again now. You should receive the email within 2 minutes.",
  internal: false,
  created_at: 3.days.ago + 25.minutes
)

Comment.find_or_create_by!(
  ticket: ticket1,
  user: user1,
  body: "Got the email and was able to reset my password! Thank you so much for the quick help!",
  internal: false,
  created_at: 3.days.ago + 30.minutes
)

# Ticket 2: Payment not processing (RESOLVED)
Comment.find_or_create_by!(
  ticket: ticket2,
  user: agent2,
  body: "Hi Sarah, I can see the error in our logs. Let me investigate this for you.",
  internal: false,
  created_at: 5.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket2,
  user: agent2,
  body: "Internal: Payment gateway was experiencing issues between 2-4 PM EST. Multiple users affected. Gateway team has been notified.",
  internal: true,
  created_at: 5.days.ago + 10.minutes
)

Comment.find_or_create_by!(
  ticket: ticket2,
  user: agent2,
  body: "The payment gateway issue has been resolved. Could you please try your transaction again? Your card won't be charged multiple times - we've cleared the failed attempts.",
  internal: false,
  created_at: 5.days.ago + 2.hours
)

Comment.find_or_create_by!(
  ticket: ticket2,
  user: user2,
  body: "Just tried again and it worked! Payment went through successfully. Thanks for fixing this so quickly!",
  internal: false,
  created_at: 5.days.ago + 2.hours + 15.minutes
)

# Ticket 3: Feature request: Dark mode (OPEN)
Comment.find_or_create_by!(
  ticket: ticket3,
  user: user3,
  body: "I work late nights and the bright interface is really straining my eyes. Would love to see this feature!",
  internal: false,
  created_at: 2.days.ago
)

# Ticket 4: App crashes when uploading file (RESOLVED)
Comment.find_or_create_by!(
  ticket: ticket4,
  user: agent1,
  body: "Thanks for reporting this, John. Can you tell me what type of PDF you're trying to upload? Is it a scanned document or a text-based PDF?",
  internal: false,
  created_at: 6.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket4,
  user: user1,
  body: "It's a scanned document, about 8MB. I've tried with 3 different PDFs and they all cause the same crash.",
  internal: false,
  created_at: 6.days.ago + 1.hour
)

Comment.find_or_create_by!(
  ticket: ticket4,
  user: agent1,
  body: "Internal: Reproduced the issue. Large scanned PDFs are causing memory overflow in the preview generator. Need to increase timeout and add better error handling.",
  internal: true,
  created_at: 6.days.ago + 2.hours
)

Comment.find_or_create_by!(
  ticket: ticket4,
  user: agent1,
  body: "We've deployed a fix for this issue. The upload limit is now properly enforced at 10MB, and we've improved the error handling so it won't crash. Please try uploading your file again.",
  internal: false,
  created_at: 6.days.ago + 4.hours
)

Comment.find_or_create_by!(
  ticket: ticket4,
  user: user1,
  body: "Perfect! Just uploaded a 9MB PDF and it worked smoothly. No more crashes. Great work!",
  internal: false,
  created_at: 6.days.ago + 4.hours + 20.minutes
)

# Ticket 5: Email notifications not received (RESOLVED)
Comment.find_or_create_by!(
  ticket: ticket5,
  user: agent3,
  body: "Hi Sarah, let me check your notification settings and email delivery logs.",
  internal: false,
  created_at: 4.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket5,
  user: agent3,
  body: "I can see that emails are being sent but they're bouncing back. It looks like your email provider might be blocking our domain. Are you using a corporate email?",
  internal: false,
  created_at: 4.days.ago + 30.minutes
)

Comment.find_or_create_by!(
  ticket: ticket5,
  user: user2,
  body: "Yes, I'm using my work email. Should I ask IT to whitelist your domain?",
  internal: false,
  created_at: 4.days.ago + 1.hour
)

Comment.find_or_create_by!(
  ticket: ticket5,
  user: agent3,
  body: "Yes, please ask them to whitelist @ticketingsystem.com. In the meantime, I've sent you a test email. Let me know if you receive it after they whitelist us.",
  internal: false,
  created_at: 4.days.ago + 1.hour + 15.minutes
)

Comment.find_or_create_by!(
  ticket: ticket5,
  user: user2,
  body: "IT whitelisted the domain and I just received your test email! Notifications are working now. Thank you!",
  internal: false,
  created_at: 4.days.ago + 3.hours
)

# Ticket 6: Incorrect billing amount (IN PROGRESS)
Comment.find_or_create_by!(
  ticket: ticket6,
  user: agent2,
  body: "Hi Liam, I'm looking into your billing issue right now. Let me pull up your account details.",
  internal: false,
  created_at: 1.day.ago
)

Comment.find_or_create_by!(
  ticket: ticket6,
  user: agent2,
  body: "Internal: User was charged for annual plan instead of monthly. Looks like a UI bug during checkout - the annual option was pre-selected. Need to process refund and update subscription.",
  internal: true,
  created_at: 1.day.ago + 20.minutes
)

Comment.find_or_create_by!(
  ticket: ticket6,
  user: agent2,
  body: "I found the issue - you were accidentally charged for an annual subscription instead of monthly. I'm processing a refund for the difference ($30) right now. You should see it in 3-5 business days.",
  internal: false,
  created_at: 1.day.ago + 30.minutes
)

Comment.find_or_create_by!(
  ticket: ticket6,
  user: user3,
  body: "Thank you for looking into this! Will my monthly subscription continue normally?",
  internal: false,
  created_at: 1.day.ago + 1.hour
)

Comment.find_or_create_by!(
  ticket: ticket6,
  user: agent2,
  body: "Yes, I've corrected your subscription to monthly at $29.99. Your next billing date will be next month. I'll follow up once the refund is processed.",
  internal: false,
  created_at: 1.day.ago + 1.hour + 10.minutes
)

# Ticket 7: Slow performance on dashboard (OPEN)
Comment.find_or_create_by!(
  ticket: ticket7,
  user: user4,
  body: "This has been happening for about a week now. It's making it really hard to get work done.",
  internal: false,
  created_at: 12.hours.ago
)

# Ticket 8: Cannot delete old tickets (IN PROGRESS)
Comment.find_or_create_by!(
  ticket: ticket8,
  user: agent1,
  body: "Hi David, what error message are you seeing when you try to delete tickets?",
  internal: false,
  created_at: 2.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket8,
  user: user5,
  body: "It says 'Cannot delete this ticket because there are wiki articles referencing it.' But I don't see any wiki articles linked to these tickets.",
  internal: false,
  created_at: 2.days.ago + 45.minutes
)

Comment.find_or_create_by!(
  ticket: ticket8,
  user: agent1,
  body: "Internal: There are orphaned wiki references in the database. Need to run a cleanup script to remove dangling references.",
  internal: true,
  created_at: 2.days.ago + 1.hour
)

Comment.find_or_create_by!(
  ticket: ticket8,
  user: agent1,
  body: "I found some orphaned references in our database. I'm cleaning those up now. Give me about 30 minutes and then try deleting those tickets again.",
  internal: false,
  created_at: 2.days.ago + 1.hour + 15.minutes
)

# Ticket 9: Mobile app not syncing (RESOLVED)
Comment.find_or_create_by!(
  ticket: ticket9,
  user: agent3,
  body: "Hi Maria, this sounds like a sync delay issue. Let's troubleshoot this together.",
  internal: false,
  created_at: 7.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket9,
  user: agent3,
  body: "Can you try pulling down on the main screen to force a refresh? Also, what version of the mobile app are you using?",
  internal: false,
  created_at: 7.days.ago + 15.minutes
)

Comment.find_or_create_by!(
  ticket: ticket9,
  user: user6,
  body: "I'm on version 2.1.3. I tried the pull-to-refresh but it's still not syncing. Changes I make on web don't show up on mobile even after an hour.",
  internal: false,
  created_at: 7.days.ago + 1.hour
)

Comment.find_or_create_by!(
  ticket: ticket9,
  user: agent3,
  body: "Version 2.1.3 has a known sync bug. Please update to version 2.1.5 from the app store - it fixes this issue. After updating, log out and log back in to force a full sync.",
  internal: false,
  created_at: 7.days.ago + 1.hour + 30.minutes
)

Comment.find_or_create_by!(
  ticket: ticket9,
  user: user6,
  body: "Updated the app and logged back in. Everything is syncing perfectly now! Thanks for the help!",
  internal: false,
  created_at: 7.days.ago + 2.hours
)

# Ticket 10: Two-factor authentication issues (RESOLVED)
Comment.find_or_create_by!(
  ticket: ticket10,
  user: agent2,
  body: "Hi Emma, I understand this is urgent. Let me help you regain access to your account.",
  internal: false,
  created_at: 8.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket10,
  user: agent2,
  body: "For security purposes, I need to verify your identity. Can you confirm the last 4 digits of the phone number on file and your account creation date?",
  internal: false,
  created_at: 8.days.ago + 10.minutes
)

Comment.find_or_create_by!(
  ticket: ticket10,
  user: user4,
  body: "Last 4 digits are 7392 and I created my account in March 2024.",
  internal: false,
  created_at: 8.days.ago + 25.minutes
)

Comment.find_or_create_by!(
  ticket: ticket10,
  user: agent2,
  body: "Internal: Identity verified. Temporarily disabling 2FA for this account so user can log in and reconfigure.",
  internal: true,
  created_at: 8.days.ago + 30.minutes
)

Comment.find_or_create_by!(
  ticket: ticket10,
  user: agent2,
  body: "I've temporarily disabled 2FA on your account. You can now log in with just your password. Once logged in, please go to Security Settings and set up 2FA again. I recommend using an authenticator app instead of SMS for better reliability.",
  internal: false,
  created_at: 8.days.ago + 35.minutes
)

Comment.find_or_create_by!(
  ticket: ticket10,
  user: user4,
  body: "I'm back in! Setting up Google Authenticator now as you suggested. Thank you so much for the quick response!",
  internal: false,
  created_at: 8.days.ago + 50.minutes
)

# Ticket 11: Export data feature not working (OPEN)
Comment.find_or_create_by!(
  ticket: ticket11,
  user: user5,
  body: "I've tried on both Chrome and Firefox. The button just doesn't do anything when I click it.",
  internal: false,
  created_at: 18.hours.ago
)

# Ticket 12: Profile picture upload fails (IN PROGRESS)
Comment.find_or_create_by!(
  ticket: ticket12,
  user: agent1,
  body: "Hi Maria, let me check what's happening with the profile picture upload.",
  internal: false,
  created_at: 3.days.ago
)

Comment.find_or_create_by!(
  ticket: ticket12,
  user: agent1,
  body: "Are you seeing any error message, or does it just fail silently? Also, what's the approximate file size?",
  internal: false,
  created_at: 3.days.ago + 20.minutes
)

Comment.find_or_create_by!(
  ticket: ticket12,
  user: user6,
  body: "No error message, it just shows a loading spinner for a few seconds then stops. The file is about 1.5MB.",
  internal: false,
  created_at: 3.days.ago + 2.hours
)

Comment.find_or_create_by!(
  ticket: ticket12,
  user: agent1,
  body: "Internal: Looks like the image processing service is timing out on certain image dimensions. Need to optimize the resize algorithm.",
  internal: true,
  created_at: 3.days.ago + 3.hours
)

# === Create Additional Tickets for Agent Stats ===

# Agent 1 (Jane) - High performer with varied ticket history
# Completed tickets from various time periods
15.times do |i|
  days_ago = rand(1..60)
  Ticket.create!(
    title: "Ticket #{i + 100} - #{['Login issue', 'Bug report', 'Feature request', 'Data export', 'UI problem'].sample}",
    description: "This is a test ticket for agent performance statistics.",
    status: [:resolved, :closed].sample,
    priority: [:low, :medium, :high, :urgent].sample,
    user: [user1, user2, user3, user4, user5, user6].sample,
    assigned_agent: agent1,
    created_at: days_ago.days.ago,
    updated_at: (days_ago - rand(0..2)).days.ago
  )
end

# Agent 1 - Active tickets (today and this week)
5.times do |i|
  Ticket.create!(
    title: "Active Ticket #{i + 200} - #{['Performance issue', 'Account problem', 'Payment query'].sample}",
    description: "Currently being worked on.",
    status: [:open, :in_progress].sample,
    priority: [:medium, :high].sample,
    user: [user1, user2, user3, user4].sample,
    assigned_agent: agent1,
    created_at: rand(0..3).days.ago,
    updated_at: rand(0..12).hours.ago
  )
end

# Agent 1 - Completed today
3.times do |i|
  Ticket.create!(
    title: "Today's Ticket #{i + 300} - Quick fix",
    description: "Resolved today.",
    status: :resolved,
    priority: [:low, :medium].sample,
    user: [user1, user2, user3].sample,
    assigned_agent: agent1,
    created_at: rand(6..20).hours.ago,
    updated_at: rand(1..5).hours.ago
  )
end

# Agent 1 - Completed this week
7.times do |i|
  Ticket.create!(
    title: "This Week Ticket #{i + 400} - #{['Email issue', 'Access problem', 'Configuration'].sample}",
    description: "Resolved this week.",
    status: [:resolved, :closed].sample,
    priority: [:low, :medium, :high].sample,
    user: [user1, user2, user3, user4, user5].sample,
    assigned_agent: agent1,
    created_at: rand(1..6).days.ago,
    updated_at: rand(0..5).days.ago
  )
end

# Agent 2 (Mike) - Moderate performer
10.times do |i|
  days_ago = rand(1..45)
  Ticket.create!(
    title: "Agent2 Ticket #{i + 500} - #{['Billing', 'Subscription', 'Payment'].sample}",
    description: "Ticket for agent 2 stats.",
    status: [:resolved, :closed].sample,
    priority: [:low, :medium, :high, :urgent].sample,
    user: [user1, user2, user3, user4, user5, user6].sample,
    assigned_agent: agent2,
    created_at: days_ago.days.ago,
    updated_at: (days_ago - rand(0..2)).days.ago
  )
end

# Agent 2 - Active tickets
3.times do |i|
  Ticket.create!(
    title: "Agent2 Active #{i + 600}",
    description: "In progress.",
    status: [:open, :in_progress].sample,
    priority: [:medium, :high, :urgent].sample,
    user: [user2, user3, user4].sample,
    assigned_agent: agent2,
    created_at: rand(0..2).days.ago,
    updated_at: rand(0..8).hours.ago
  )
end

# Agent 2 - Completed this week
5.times do |i|
  Ticket.create!(
    title: "Agent2 Week #{i + 700}",
    description: "Completed this week.",
    status: :resolved,
    priority: [:low, :medium, :high].sample,
    user: [user1, user2, user3, user4].sample,
    assigned_agent: agent2,
    created_at: rand(1..6).days.ago,
    updated_at: rand(0..4).days.ago
  )
end

# Agent 3 (Sarah) - Lower volume but good quality
8.times do |i|
  days_ago = rand(1..30)
  Ticket.create!(
    title: "Agent3 Ticket #{i + 800} - #{['Notification', 'Settings', 'Profile'].sample}",
    description: "Ticket for agent 3 stats.",
    status: [:resolved, :closed].sample,
    priority: [:low, :medium, :high].sample,
    user: [user1, user2, user3, user4, user5, user6].sample,
    assigned_agent: agent3,
    created_at: days_ago.days.ago,
    updated_at: (days_ago - rand(0..1)).days.ago
  )
end

# Agent 3 - Active tickets
2.times do |i|
  Ticket.create!(
    title: "Agent3 Active #{i + 900}",
    description: "Currently working.",
    status: [:open, :in_progress].sample,
    priority: [:low, :medium].sample,
    user: [user5, user6].sample,
    assigned_agent: agent3,
    created_at: rand(0..1).days.ago,
    updated_at: rand(0..6).hours.ago
  )
end

# Agent 3 - Completed this month
4.times do |i|
  Ticket.create!(
    title: "Agent3 Month #{i + 1000}",
    description: "Completed this month.",
    status: :resolved,
    priority: [:low, :medium].sample,
    user: [user1, user2, user3].sample,
    assigned_agent: agent3,
    created_at: rand(7..25).days.ago,
    updated_at: rand(5..20).days.ago
  )
end

# Some unassigned tickets for realism
5.times do |i|
  Ticket.create!(
    title: "Unassigned Ticket #{i + 1100} - Needs attention",
    description: "Waiting for agent assignment.",
    status: :open,
    priority: [:low, :medium, :high].sample,
    user: [user1, user2, user3, user4, user5, user6].sample,
    created_at: rand(0..2).days.ago,
    updated_at: rand(0..2).days.ago
  )
end

# Refresh timestamps so seeded data always looks current.
# (We keep data idempotent; this just re-dates it relative to seed_now.)

# Tickets: make them look like they were created/updated recently
Ticket.find_each do |ticket|
  created_offset = rand(0..60).days + rand(0..23).hours
  updated_offset = rand(0..7).days + rand(0..23).hours

  created_at = seed_now - created_offset
  updated_at = [created_at + rand(0..48).hours, seed_now - updated_offset].max

  ticket.update_columns(created_at: created_at, updated_at: updated_at)
end

# Comments: keep ordering but refresh to be within ~last 10 days
Comment.order(:id).find_each.with_index do |comment, idx|
  base = seed_now - rand(0..10).days
  comment.update_columns(created_at: base + idx.minutes, updated_at: base + idx.minutes)
end

# Wikis: recent-ish updates
Wiki.find_each do |wiki|
  t = seed_now - rand(0..30).days
  wiki.update_columns(created_at: t, updated_at: t)
end

# Users: set to a recent creation time (leave passwords/roles unchanged)
User.find_each do |user|
  t = seed_now - rand(0..30).days
  user.update_columns(created_at: t, updated_at: t)
end

puts "Seeding complete." if $stdout.tty?
