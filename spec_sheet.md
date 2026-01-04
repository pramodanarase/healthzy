# Healthzy - Application Specification Document (spec_sheet.md)

**Project Name:** Healthzy  
**Tagline:** "Be Wealthy, Be Healthzy."  
**Version:** 1.0 (Cost-Optimized Backend)  
**Target Platforms:** iOS & Android (Single Codebase)  
**Technology Stack:** Flutter (Frontend), Google Sheets (Backend/Database), SQLite (Local Storage), Google Apps Script (Cloud Functions Alternative)

---

## 1. Executive Summary

Healthzy is a premium health coaching platform designed to bridge the gap between clients and expert wellness coaches. Unlike generic AI fitness apps, Healthzy relies on human accountability. The system ensures user commitment via an initial "Commitment Fee" (₹50) and offers structured, long-term coaching packages. The core loop involves weekly planning by coaches and daily execution/reporting by users.

**Backend Strategy:** To minimize hosting costs during initial launch, Google Sheets will serve as the primary database. All user and coach data will be stored in Google Sheets, with local SQLite database on client devices for offline support and faster access. Once the platform scales and storage is purchased, data will migrate to Firebase hosted storage.

---

## 2. User Roles & Personas

### A. The Client (User)
- **Goal:** Wants to lose weight, gain flexibility, or manage lifestyle diseases (PCOS, Diabetes).
- **Pain Point:** Lacks motivation and knowledge; needs someone to look at their plate and tell them if they are eating right.

### B. The Health Coach (Expert)
- **Goal:** Efficiently manage 20-50 clients without burnout.
- **Need:** Tools to quickly assign plans, visualize client data, and intervene when a client falls off the wagon.

### C. The Super Admin (You/Owner)
- **Goal:** Revenue management, quality control, and assigning the right client to the right coach based on language/goals.

---

## 3. Detailed Feature Requirements

### Module 1: Authentication & Onboarding (The "Filter" Gate)

#### OTP Login
- **Implementation:** Mobile number login via Google Sheets + Twilio/SMS Gateway (cost-effective alternative to Firebase Auth)
- **Flow:**
  1. User enters phone number
  2. App generates OTP and stores in Google Sheets (temporary OTP table)
  3. Send OTP via SMS gateway
  4. Verify OTP against Google Sheets
  5. Create user record in Google Sheets "Users" tab
  6. Store session in local SQLite

#### The "Commitment Gate"
- Immediately after signup, the user is blocked from entering the dashboard.
- **Payment Screen:** "Pay ₹50 to verify authenticity and start your Healthzy journey."
- **Gateway Integration:** Razorpay/Paytm (for India context) or Stripe.
- **Payment Verification:**
  - Payment webhook updates Google Sheets "Users" tab with payment status
  - Local SQLite updated for offline access
  - Unlock dashboard after successful payment verification

#### The "Anamnesis" (Deep Health Intake)
- **Coach Insight:** We need more than just weight.
- **Fields:** Age, Height, Weight, Target Weight, Medical History (Thyroid/BP/Diabetes), Food Allergies, Wake-up time, Bedtime, Activity Level (Sedentary/Active).
- **Uploads:** Recent Medical Reports (PDF/Image)
  - Store images in Google Drive (free tier)
  - Store Drive links in Google Sheets
  - Cache images locally in SQLite for offline viewing

---

### Module 2: The User App (Flutter Client)

#### 1. Home Dashboard
- **The "Today" Card:** A clear list of tasks for the day (e.g., "Breakfast: Oatmeal", "Yoga: Sun Salutation A", "Walk: 5000 Steps").
  - Data source: Google Sheets "Plans" tab (synced to local SQLite)
  - Display from local SQLite for instant loading
  - Background sync with Google Sheets
- **Adherence Score:** A visual circle showing % of tasks completed today.
  - Calculated from local SQLite "Daily_Logs" table
  - Sync calculation to Google Sheets for coach visibility

#### 2. The Logging System (Proof of Work)

**Food Log:**
- User snaps a photo of their meal
- **Constraint:** Must select "Pre-workout", "Breakfast", "Lunch", "Dinner"
- **Storage Strategy:**
  1. Save image locally in SQLite (blob) for immediate access
  2. Upload to Google Drive (free tier)
  3. Store Drive link in Google Sheets "Daily_Logs" tab
  4. Background sync when online

**Yoga/Exercise Log:**
- Option to upload a timelapse video or a "Post-workout Selfie"
- **Storage:** Same strategy as food logs (local → Google Drive → Google Sheets)

**Step Counter Integration:**
- Auto-sync with Google Fit (Android) and HealthKit (iOS)
- Store steps in local SQLite immediately
- Batch sync to Google Sheets "Daily_Logs" tab (every hour or on app open)

#### 3. The Subscription Store
- Display Packages unlocked by Admin:
  - 2 Months (Kickstarter)
  - 3 Months (Transformation)
  - 6 Months (Lifestyle Change)
  - Yearly (Maintenance)
- Package data stored in Google Sheets "Packages" tab
- Subscription status in "Users" tab
- Local cache in SQLite for offline viewing

#### 4. Communication
- **Chat:** 1-on-1 text chat with the assigned coach
  - Messages stored in Google Sheets "Chat" tab
  - Real-time sync using polling (every 5-10 seconds) or WebSocket via Google Apps Script
  - Local SQLite stores last 100 messages for offline viewing
- **SOS Button:** "I'm feeling weak/dizzy" – Sends immediate high-priority alert to Coach
  - Creates urgent entry in Google Sheets "Alerts" tab
  - Triggers notification via Google Apps Script (email/SMS to coach)

---

### Module 3: The Health Coach Web Panel (Admin/Tablet View)

#### Client Roster
- A list of assigned clients with a "Traffic Light" system:
  - 🟢 **Green:** Logged all meals/steps today (calculated from Google Sheets "Daily_Logs")
  - 🟡 **Yellow:** Missed one meal or steps low
  - 🔴 **Red:** No activity for 24 hours (Needs a call)
- Data source: Google Sheets "Users" and "Daily_Logs" tabs
- Real-time updates via polling or Google Apps Script webhook

#### The "Plan Builder" (Library System)
- Coaches should not type manually every time.
- **Diet Library:** Drag-and-drop meals (e.g., "Keto Salad", "Dal Chawal - 1 Bowl") into the user's weekly calendar
  - Library stored in Google Sheets "Diet_Library" tab
  - Plans stored in Google Sheets "Plans" tab
- **Yoga Library:** Select flows (e.g., "Surya Namaskar x 12") and assign them to days
  - Library stored in Google Sheets "Yoga_Library" tab

#### Adjust & Intervene
- If a user marks "Unable to do Cardio" due to knee pain, the Coach receives a prompt to "Readjust Schedule."
- Coach can swap "Running" with "Chair Yoga" instantly for that user
- Updates Google Sheets "Plans" tab
- User app syncs on next open

---

### Module 4: The Super Admin Panel

- **Unassigned User Queue:** List of users who paid ₹50 but have no coach
  - Query Google Sheets "Users" tab where `assigned_coach` is empty
- **Coach Assignment Logic:** Manual dropdown to assign specific user to specific coach
  - Update Google Sheets "Users" tab
- **Financials:** Total Revenue, Active Subscriptions, Coach Payout calculations
  - Aggregate data from Google Sheets "Users" and "Payments" tabs
  - Use Google Sheets formulas for calculations

---

## 4. Technical Specifications (For Developer)

### A. Tech Stack

**Frontend:**
- Flutter (v3.x+)
- State Management: Riverpod or BLoC (Strict architecture required)

**Backend/Database:**
- **Primary:** Google Sheets (via Google Sheets API)
- **Local Storage:** SQLite (using `sqflite` package)
- **File Storage:** Google Drive (free tier, via Google Drive API)
- **Cloud Logic:** Google Apps Script (for webhooks, notifications, calculations)

**Authentication:**
- OTP via SMS Gateway (Twilio/AWS SNS) or Google Sheets + custom logic
- Session management in local SQLite

**Payment:**
- Razorpay/Paytm/Stripe (webhook updates Google Sheets)

### B. Google Sheets Database Structure

The Google Sheets workbook will contain multiple tabs (sheets) acting as database tables:

#### Sheet 1: "Users"
| Column | Type | Description |
|--------|------|-------------|
| user_id | Text | Unique identifier (phone number or UUID) |
| phone | Text | Phone number |
| name | Text | User name |
| age | Number | Age |
| height | Number | Height in cm |
| weight | Number | Current weight in kg |
| target_weight | Number | Target weight in kg |
| medical_history | Text | Comma-separated conditions |
| allergies | Text | Comma-separated allergies |
| wake_time | Text | Wake-up time (HH:MM) |
| bed_time | Text | Bedtime (HH:MM) |
| activity_level | Text | Sedentary/Active |
| medical_reports | Text | Google Drive links (comma-separated) |
| commitment_fee_paid | Boolean | TRUE/FALSE |
| payment_date | Date | Date of ₹50 payment |
| subscription_status | Text | active/expired/pending |
| subscription_plan | Text | 2_month/3_month/6_month/yearly |
| subscription_start | Date | Subscription start date |
| subscription_expiry | Date | Subscription expiry date |
| assigned_coach | Text | Coach ID |
| assigned_date | Date | Date assigned to coach |
| created_at | Date | Account creation date |
| last_active | Date | Last app activity |

#### Sheet 2: "Daily_Logs"
| Column | Type | Description |
|--------|------|-------------|
| log_id | Text | Unique log ID |
| user_id | Text | User ID |
| date | Date | Log date (YYYY-MM-DD) |
| meal_breakfast | Text | Google Drive image link |
| meal_breakfast_time | Text | Time (HH:MM) |
| meal_lunch | Text | Google Drive image link |
| meal_lunch_time | Text | Time (HH:MM) |
| meal_dinner | Text | Google Drive image link |
| meal_dinner_time | Text | Time (HH:MM) |
| meal_pre_workout | Text | Google Drive image link |
| meal_pre_workout_time | Text | Time (HH:MM) |
| steps | Number | Step count |
| step_goal | Number | Daily step goal |
| yoga_completed | Boolean | TRUE/FALSE |
| yoga_video | Text | Google Drive video link |
| exercise_completed | Boolean | TRUE/FALSE |
| exercise_type | Text | Exercise type |
| exercise_proof | Text | Google Drive image/video link |
| mood | Text | User mood |
| adherence_score | Number | Percentage (0-100) |
| created_at | Date | Log creation timestamp |

#### Sheet 3: "Plans"
| Column | Type | Description |
|--------|------|-------------|
| plan_id | Text | Unique plan ID |
| user_id | Text | User ID |
| week_start | Date | Week start date |
| week_end | Date | Week end date |
| monday_diet | Text | JSON string of meals |
| monday_exercise | Text | JSON string of exercises |
| tuesday_diet | Text | JSON string of meals |
| tuesday_exercise | Text | JSON string of exercises |
| wednesday_diet | Text | JSON string of meals |
| wednesday_exercise | Text | JSON string of exercises |
| thursday_diet | Text | JSON string of meals |
| thursday_exercise | Text | JSON string of exercises |
| friday_diet | Text | JSON string of meals |
| friday_exercise | Text | JSON string of exercises |
| saturday_diet | Text | JSON string of meals |
| saturday_exercise | Text | JSON string of exercises |
| sunday_diet | Text | JSON string of meals |
| sunday_exercise | Text | JSON string of exercises |
| created_by | Text | Coach ID |
| created_at | Date | Plan creation date |
| last_modified | Date | Last modification date |

#### Sheet 4: "Coaches"
| Column | Type | Description |
|--------|------|-------------|
| coach_id | Text | Unique coach ID |
| name | Text | Coach name |
| email | Text | Coach email |
| phone | Text | Coach phone |
| languages | Text | Comma-separated languages |
| specialties | Text | Comma-separated specialties |
| max_clients | Number | Maximum clients |
| active_clients | Number | Current active clients |
| created_at | Date | Coach registration date |

#### Sheet 5: "Diet_Library"
| Column | Type | Description |
|--------|------|-------------|
| meal_id | Text | Unique meal ID |
| name | Text | Meal name |
| description | Text | Meal description |
| calories | Number | Calories |
| category | Text | Meal category |
| image_url | Text | Google Drive image link |
| created_by | Text | Coach ID |
| created_at | Date | Creation date |

#### Sheet 6: "Yoga_Library"
| Column | Type | Description |
|--------|------|-------------|
| flow_id | Text | Unique flow ID |
| name | Text | Flow name |
| description | Text | Flow description |
| duration | Number | Duration in minutes |
| difficulty | Text | beginner/intermediate/advanced |
| instructions | Text | JSON array of instructions |
| video_url | Text | Google Drive video link |
| created_by | Text | Coach ID |
| created_at | Date | Creation date |

#### Sheet 7: "Chat"
| Column | Type | Description |
|--------|------|-------------|
| message_id | Text | Unique message ID |
| user_id | Text | User ID |
| coach_id | Text | Coach ID |
| sender | Text | user/coach |
| message | Text | Message content |
| timestamp | Date | Message timestamp |
| read | Boolean | TRUE/FALSE |

#### Sheet 8: "Alerts"
| Column | Type | Description |
|--------|------|-------------|
| alert_id | Text | Unique alert ID |
| user_id | Text | User ID |
| coach_id | Text | Coach ID |
| type | Text | sos/at_risk/inactive |
| message | Text | Alert message |
| priority | Text | high/medium/low |
| status | Text | new/acknowledged/resolved |
| created_at | Date | Alert timestamp |

#### Sheet 9: "Payments"
| Column | Type | Description |
|--------|------|-------------|
| payment_id | Text | Unique payment ID |
| user_id | Text | User ID |
| amount | Number | Payment amount |
| type | Text | commitment_fee/subscription |
| plan | Text | Subscription plan (if applicable) |
| gateway | Text | razorpay/paytm/stripe |
| transaction_id | Text | Gateway transaction ID |
| status | Text | success/failed/pending |
| created_at | Date | Payment timestamp |

#### Sheet 10: "OTP_Temp"
| Column | Type | Description |
|--------|------|-------------|
| phone | Text | Phone number |
| otp | Text | OTP code |
| expires_at | Date | OTP expiry timestamp |
| verified | Boolean | TRUE/FALSE |

### C. Local SQLite Database Schema

The app will maintain a local SQLite database for offline support and faster access:

#### Table: users
- Same columns as Google Sheets "Users" tab
- Primary key: user_id
- Indexes on: phone, assigned_coach

#### Table: daily_logs
- Same columns as Google Sheets "Daily_Logs" tab
- Primary key: log_id
- Indexes on: user_id, date
- Additional: image_blob (for offline image storage)

#### Table: plans
- Same columns as Google Sheets "Plans" tab
- Primary key: plan_id
- Indexes on: user_id, week_start

#### Table: chat_messages
- Same columns as Google Sheets "Chat" tab
- Primary key: message_id
- Indexes on: user_id, timestamp
- Limit: Store last 100 messages per conversation

#### Table: diet_library
- Same columns as Google Sheets "Diet_Library" tab
- Cached for offline access

#### Table: yoga_library
- Same columns as Google Sheets "Yoga_Library" tab
- Cached for offline access

#### Table: sync_status
| Column | Type | Description |
|--------|------|-------------|
| table_name | Text | Table name |
| last_sync | Date | Last sync timestamp |
| sync_status | Text | success/failed/pending |

### D. Data Sync Strategy

**Sync Rules:**
1. **Read Operations:** Always read from local SQLite first (instant)
2. **Write Operations:**
   - Write to local SQLite immediately (offline support)
   - Queue for Google Sheets sync
   - Background sync when online
3. **Conflict Resolution:**
   - Google Sheets is source of truth
   - On sync, compare timestamps
   - Latest write wins
4. **Sync Frequency:**
   - On app open
   - Every 5 minutes when app is active
   - Before critical operations (payment, plan assignment)
   - Manual refresh button

**Sync Implementation:**
- Use `googleapis` package for Google Sheets API
- Batch operations to reduce API calls
- Error handling and retry logic
- Progress indicators for large syncs

### E. Google Apps Script Functions

Create Google Apps Script functions to handle:
1. **OTP Generation:** Generate and store OTP in "OTP_Temp" sheet
2. **Notification Triggers:** Send email/SMS when alerts are created
3. **Weekly Calculations:** Calculate adherence scores, averages
4. **Inactive User Detection:** Flag users inactive for 48 hours
5. **Webhook Endpoints:** For payment gateway callbacks

### F. 3rd Party Integrations

- **Razorpay/Stripe:** For the ₹50 auth fee and Package payments
  - Webhook updates Google Sheets "Payments" tab
- **SMS Gateway (Twilio/AWS SNS):** For OTP delivery
- **Google Drive API:** For image/video storage
- **Google Fit/HealthKit:** For step counter integration
- **Push Notifications:** 
  - Use local notifications (flutter_local_notifications)
  - For remote: Google Apps Script can trigger via FCM (if Firebase project created later)
  - Alternative: Email notifications via Google Apps Script

---

## 5. Flow Logic (The "Expert" Touch)

### The Readjustment Loop:
1. User fails to complete tasks for 2 days
2. System flags User as "At Risk" in Google Sheets "Alerts" tab
3. Google Apps Script sends notification to Coach
4. Coach gets a notification: "Client X is struggling."
5. Coach clicks "Simplify Plan" in web panel
6. Updates Google Sheets "Plans" tab
7. User app syncs on next open
8. System temporarily reduces calorie deficit and exercise intensity for 3 days
9. User gets easier tasks → Psychological win
10. Gradually ramp back up

---

## 6. Migration Path to Firebase

**When to Migrate:**
- User base exceeds 1000 active users
- Google Sheets API quota limits reached
- Need real-time features (WebSocket)
- Storage costs justify Firebase pricing

**Migration Strategy:**
1. **Phase 1:** Set up Firebase project alongside Google Sheets
2. **Phase 2:** Implement dual-write (write to both Sheets and Firebase)
3. **Phase 3:** Migrate historical data from Sheets to Firestore
4. **Phase 4:** Switch reads to Firebase
5. **Phase 5:** Deprecate Google Sheets (keep as backup)

**Data Migration Script:**
- Export all Google Sheets data to JSON
- Transform to Firestore structure
- Bulk import to Firestore
- Verify data integrity
- Update app to use Firebase SDK

---

## 7. Cost Analysis

### Google Sheets (Current Solution)
- **Google Sheets:** Free (up to 10 million cells)
- **Google Drive:** 15GB free (sufficient for initial images)
- **Google Apps Script:** Free (20,000 requests/day)
- **Google Sheets API:** Free (100 requests/100 seconds/user)
- **Total Monthly Cost:** ₹0 (for initial launch)

### Firebase (Future Solution)
- **Firestore:** Pay per read/write (scales with usage)
- **Storage:** Pay per GB stored
- **Cloud Functions:** Pay per invocation
- **Estimated Cost:** ₹500-5000/month (depending on scale)

---

## 8. Deliverables Timeline (Estimate)

- **Phase 1 (Week 1-2):** UI Design (Figma) & Project Setup
  - Set up Google Sheets structure
  - Configure Google APIs
  - Set up SQLite local database
  
- **Phase 2 (Week 3-4):** Authentication, Payment (₹50 Gate), and Onboarding Forms
  - OTP system with Google Sheets
  - Payment gateway integration
  - Anamnesis form with Google Drive upload
  
- **Phase 3 (Week 5-7):** Coach Dashboard (Plan creation) & User Dashboard (View Plan)
  - Google Sheets API integration
  - Local SQLite sync
  - Plan builder with Google Sheets
  
- **Phase 4 (Week 8-9):** Logging system (Camera, Steps API) & Chat
  - Image upload to Google Drive
  - Google Sheets logging
  - Chat with Google Sheets backend
  
- **Phase 5 (Week 10):** Testing & Deployment to App Stores
  - Sync testing
  - Offline mode testing
  - Performance optimization

---

## 9. Technical Considerations

### Limitations of Google Sheets Approach:
1. **API Rate Limits:** 100 requests per 100 seconds per user
   - **Solution:** Batch operations, local caching, smart sync
2. **Real-time Updates:** No native WebSocket support
   - **Solution:** Polling every 5-10 seconds, or Google Apps Script webhook
3. **Complex Queries:** Limited query capabilities
   - **Solution:** Use Google Apps Script for complex operations
4. **File Size Limits:** 10 million cells per sheet
   - **Solution:** Archive old data, use multiple sheets if needed

### Advantages:
1. **Zero Hosting Cost:** Perfect for MVP and initial launch
2. **Easy Data Access:** View/edit data directly in Google Sheets
3. **No Database Management:** No server maintenance
4. **Scalable Migration:** Easy to migrate to Firebase later
5. **Backup:** Google Sheets automatically backed up

---

## 10. Security Considerations

1. **Google Sheets Access:**
   - Use Service Account with limited permissions
   - Restrict sheet access to specific email addresses
   - Use OAuth 2.0 for user-specific access

2. **API Keys:**
   - Store in environment variables
   - Never commit to version control
   - Rotate keys regularly

3. **Data Privacy:**
   - Encrypt sensitive data (medical history) before storing
   - Use row-level access if possible
   - Implement data retention policies

4. **Payment Security:**
   - Never store card details
   - Use secure payment tokens
   - Verify payments server-side (Google Apps Script)

---

## 11. Next Steps

1. **Set up Google Cloud Project:**
   - Create Google Cloud project
   - Enable Google Sheets API
   - Enable Google Drive API
   - Create Service Account
   - Generate API credentials

2. **Create Google Sheets Workbook:**
   - Create all required sheets (tabs)
   - Set up column headers
   - Configure sharing permissions
   - Test API access

3. **Set up Google Apps Script:**
   - Create script project
   - Implement OTP, notifications, webhooks
   - Deploy as web app

4. **Implement Local SQLite:**
   - Design database schema
   - Create migration scripts
   - Implement sync logic

5. **Begin Development:**
   - Start with authentication module
   - Implement sync service
   - Build features incrementally

---

**Document Version:** 1.0 (Google Sheets Backend)  
**Last Updated:** December 12, 2024  
**Status:** Ready for Development

