# Healthzy Specification Analysis

## Executive Summary

**Healthzy** is a premium health coaching platform connecting clients with expert wellness coaches. The platform emphasizes human accountability over AI, using a commitment fee model (₹50) and structured coaching packages.

**Current Status**: Basic Flutter "Hello World" app exists
**Target**: Full-featured health coaching platform with 3 user roles

---

## 1. Architecture Overview

### Technology Stack (As Specified)
- **Frontend**: Flutter (v3.x+) - ✅ Already set up
- **State Management**: Riverpod or BLoC - ⚠️ Needs implementation
- **Backend**: Firebase (Firestore, Auth, Cloud Functions)
- **Payment**: Razorpay/Paytm (India) or Stripe
- **Health Data**: Google Fit (Android) & HealthKit (iOS)
- **Notifications**: Firebase Cloud Messaging (FCM)

### Platform Support
- ✅ iOS - Configured
- ✅ Android - Configured  
- ✅ macOS - Enabled (for development/testing)
- ⚠️ Web Panel - Not specified (needed for Coach Dashboard)

---

## 2. User Roles & Access Levels

### A. Client (Mobile App User)
**Primary Goals:**
- Weight loss, flexibility, lifestyle disease management
- Daily task execution and logging
- Communication with assigned coach

**Key Features Needed:**
1. OTP-based authentication
2. Payment gateway integration (₹50 commitment fee)
3. Health intake form (Anamnesis)
4. Daily dashboard with tasks
5. Food/exercise logging (camera, video upload)
6. Step counter integration
7. Subscription management
8. Chat with coach
9. SOS emergency button

### B. Health Coach (Web/Tablet Panel)
**Primary Goals:**
- Manage 20-50 clients efficiently
- Create and adjust weekly plans
- Monitor client adherence
- Intervene when clients struggle

**Key Features Needed:**
1. Client roster with traffic light system (🟢🟡🔴)
2. Plan builder with library system (drag-and-drop)
3. Diet & Yoga library management
4. Real-time client activity monitoring
5. Chat interface
6. Plan adjustment tools
7. Alert system for at-risk clients

### C. Super Admin (Web Panel)
**Primary Goals:**
- Revenue management
- Quality control
- Coach-client assignment

**Key Features Needed:**
1. Unassigned user queue
2. Coach assignment interface
3. Financial dashboard
4. Subscription management
5. Coach payout calculations

---

## 3. Core Modules Breakdown

### Module 1: Authentication & Onboarding

**Components:**
1. **OTP Login**
   - Firebase Phone Authentication
   - Mobile number verification
   - Session management

2. **Commitment Gate (Payment)**
   - Block dashboard access until payment
   - Payment screen UI
   - Razorpay/Paytm/Stripe integration
   - Payment verification webhook
   - Unlock dashboard after successful payment

3. **Anamnesis (Health Intake)**
   - Multi-step form:
     - Basic info: Age, Height, Weight, Target Weight
     - Medical: History (Thyroid/BP/Diabetes), Allergies
     - Lifestyle: Wake-up time, Bedtime, Activity Level
   - File upload: Medical reports (PDF/Image)
   - Data validation
   - Store in Firestore

**Technical Requirements:**
- `firebase_auth` package
- `razorpay_flutter` or `flutter_stripe`
- `image_picker` for medical reports
- `file_picker` for PDF uploads
- Form validation logic

---

### Module 2: User App (Flutter Mobile)

#### 2.1 Home Dashboard
**Components:**
- Today's task list (meals, exercises, steps)
- Adherence score (circular progress indicator)
- Quick action buttons
- Coach status indicator

**UI Elements:**
- Task cards with checkboxes
- Progress circle widget
- Meal timing indicators
- Step counter display

#### 2.2 Logging System
**Food Logging:**
- Camera integration (`camera` package)
- Image capture and upload
- Meal type selection (Pre-workout, Breakfast, Lunch, Dinner)
- Timestamp tracking
- Upload to Firebase Storage
- Link to Firestore daily_logs

**Exercise/Yoga Logging:**
- Video upload option (`video_player`, `image_picker`)
- Timelapse support
- Post-workout selfie
- Exercise type selection
- Completion status

**Step Counter:**
- `health` package for HealthKit/Google Fit
- Background sync
- Daily step goals
- Progress tracking

#### 2.3 Subscription Store
**Features:**
- Package display (2M, 3M, 6M, Yearly)
- Pricing information
- Purchase flow
- Subscription status
- Renewal reminders

#### 2.4 Communication
**Chat:**
- Real-time messaging (`cloud_firestore` streams)
- 1-on-1 chat with assigned coach
- Message history
- Read receipts (optional)

**SOS Button:**
- High-priority alert to coach
- Push notification trigger
- Emergency contact option
- Status tracking

---

### Module 3: Health Coach Web Panel

**Platform Decision Needed:**
- Flutter Web (same codebase)
- Separate React/Vue.js app
- Admin dashboard framework

**Key Features:**

1. **Client Roster**
   - List view with traffic light indicators
   - Filter by status (Green/Yellow/Red)
   - Search functionality
   - Client details modal

2. **Plan Builder**
   - Weekly calendar view
   - Drag-and-drop interface
   - Diet library (reusable meals)
   - Yoga library (reusable flows)
   - Template system
   - Copy/paste between clients

3. **Monitoring & Intervention**
   - Real-time activity feed
   - Alert system for at-risk clients
   - Quick adjustment tools
   - Plan simplification feature
   - Communication tools

**Technical Considerations:**
- Real-time data sync (Firestore listeners)
- Complex UI (calendar, drag-drop)
- Performance with 20-50 clients
- Tablet-optimized design

---

### Module 4: Super Admin Panel

**Features:**
1. **User Management**
   - Unassigned user queue
   - Coach assignment dropdown
   - User search and filters
   - Bulk operations

2. **Financial Dashboard**
   - Total revenue
   - Active subscriptions count
   - Revenue by package type
   - Coach payout calculations
   - Payment history

3. **Quality Control**
   - Coach performance metrics
   - Client satisfaction tracking
   - System health monitoring

---

## 4. Database Schema Analysis

### Proposed Firestore Structure:

```
users/
  {userId}/
    profile: {
      age: number,
      height: number,
      weight: number,
      targetWeight: number,
      medicalHistory: array,
      allergies: array,
      wakeTime: string,
      bedTime: string,
      activityLevel: string,
      medicalReports: array[urls]
    }
    subscription: {
      status: "active" | "expired" | "pending",
      plan: "2_month" | "3_month" | "6_month" | "yearly",
      expiry: timestamp,
      startDate: timestamp
    }
    assigned_coach: {
      coachId: string,
      assignedDate: timestamp
    }
    commitmentFee: {
      paid: boolean,
      amount: number,
      transactionId: string,
      paidAt: timestamp
    }

daily_logs/
  {date_userId}/  // Format: "2024-12-12_user123"
    meals: [{
      imageUrl: string,
      mealType: "breakfast" | "lunch" | "dinner" | "pre-workout",
      timestamp: timestamp,
      coachApprovalStatus: "pending" | "approved" | "needs_adjustment",
      coachNotes: string
    }],
    steps: number,
    stepGoal: number,
    yogaCompleted: boolean,
    yogaVideoUrl: string,
    exerciseCompleted: boolean,
    exerciseType: string,
    mood: string,
    adherenceScore: number

plans/
  {userId_weekStart}/  // Format: "user123_2024-12-09"
    weekStart: timestamp,
    weekEnd: timestamp,
    monday: {
      diet: [{meal: string, time: string, calories: number}],
      exercise: [{type: string, duration: number, instructions: string}]
    },
    tuesday: {...},
    // ... rest of week
    createdBy: coachId,
    createdAt: timestamp,
    lastModified: timestamp

coaches/
  {coachId}/
    profile: {
      name: string,
      email: string,
      phone: string,
      languages: array,
      specialties: array,
      maxClients: number
    }
    clients: [userId1, userId2, ...],
    performance: {
      totalClients: number,
      activeClients: number,
      averageAdherence: number
    }

diet_library/
  {mealId}/
    name: string,
    description: string,
    calories: number,
    category: string,
    imageUrl: string,
    createdBy: coachId

yoga_library/
  {flowId}/
    name: string,
    description: string,
    duration: number,
    difficulty: "beginner" | "intermediate" | "advanced",
    instructions: array,
    videoUrl: string,
    createdBy: coachId

notifications/
  {notificationId}/
    userId: string,
    type: "reminder" | "alert" | "sos" | "system",
    title: string,
    body: string,
    priority: "high" | "medium" | "low",
    sentAt: timestamp,
    read: boolean
```

### Security Rules Considerations:
- Users can only read/write their own data
- Coaches can read assigned clients' data
- Admins have full access
- Payment data should be encrypted

---

## 5. Third-Party Integrations

### Required:
1. **Firebase Services**
   - Authentication (Phone OTP)
   - Firestore (Database)
   - Storage (Images/Videos)
   - Cloud Functions (Background jobs)
   - Cloud Messaging (Push notifications)

2. **Payment Gateways**
   - Razorpay (Primary for India)
   - Paytm (Alternative)
   - Stripe (International)

3. **Health Data**
   - `health` package (HealthKit/Google Fit)
   - Permissions handling
   - Background sync

### Optional:
- Agora/Jitsi (Video calls)
- Analytics (Firebase Analytics/Mixpanel)
- Crash reporting (Firebase Crashlytics)

---

## 6. Key Flows & Logic

### Flow 1: User Onboarding
```
1. User opens app → OTP Login
2. Enter phone → Receive OTP → Verify
3. Payment Screen (₹50 commitment fee)
4. Payment success → Anamnesis form
5. Submit form → Wait for coach assignment
6. Coach assigned → Access dashboard
```

### Flow 2: Daily User Loop
```
1. Open app → See today's tasks
2. Complete breakfast → Take photo → Upload
3. Do yoga → Record/upload proof
4. Walk → Steps auto-sync
5. Check adherence score
6. Chat with coach if needed
```

### Flow 3: Coach Weekly Planning
```
1. Open coach dashboard → Select client
2. Open plan builder → Select week
3. Drag meals from library → Drop on calendar
4. Drag yoga flows → Assign to days
5. Review plan → Save
6. Client receives updated plan
```

### Flow 4: Intervention Loop
```
1. User misses tasks for 2 days
2. System flags as "At Risk"
3. Coach receives notification
4. Coach reviews client data
5. Coach clicks "Simplify Plan"
6. System reduces intensity for 3 days
7. User gets easier tasks → Psychological win
8. Gradually ramp back up
```

---

## 7. Technical Challenges & Considerations

### High Priority:
1. **State Management Architecture**
   - Choose: Riverpod vs BLoC
   - Recommendation: Riverpod (simpler, better for Firebase)
   - Need: Clear separation of concerns

2. **Real-time Data Sync**
   - Firestore listeners for live updates
   - Offline support
   - Conflict resolution

3. **Image/Video Upload**
   - Compression before upload
   - Progress indicators
   - Error handling
   - Storage optimization

4. **Background Step Tracking**
   - HealthKit/Google Fit permissions
   - Background sync
   - Battery optimization

5. **Payment Integration**
   - Secure payment flow
   - Webhook handling
   - Payment verification
   - Refund handling

### Medium Priority:
1. **Coach Dashboard Platform**
   - Flutter Web vs Separate web app
   - Performance with many clients
   - Complex UI (drag-drop, calendar)

2. **Push Notifications**
   - Scheduled notifications (8 AM, 8 PM)
   - Context-aware messages
   - Notification preferences

3. **Offline Support**
   - Cache daily plans
   - Queue uploads when offline
   - Sync when back online

### Low Priority (Future):
1. Video calls
2. Advanced analytics
3. AI meal recognition
4. Social features

---

## 8. Development Phases (10 Weeks)

### Phase 1: Foundation (Weeks 1-2)
- [ ] Project architecture setup
- [ ] State management implementation
- [ ] Firebase project setup
- [ ] UI/UX design (Figma)
- [ ] Design system creation

### Phase 2: Authentication & Payment (Weeks 3-4)
- [ ] OTP authentication
- [ ] Payment gateway integration
- [ ] Commitment gate logic
- [ ] Anamnesis form
- [ ] File upload functionality

### Phase 3: Core Features (Weeks 5-7)
- [ ] User dashboard
- [ ] Coach dashboard (web)
- [ ] Plan builder
- [ ] Library system
- [ ] Traffic light system

### Phase 4: Logging & Communication (Weeks 8-9)
- [ ] Food logging (camera)
- [ ] Exercise logging
- [ ] Step counter integration
- [ ] Chat system
- [ ] SOS button

### Phase 5: Polish & Deploy (Week 10)
- [ ] Testing (unit, widget, integration)
- [ ] Bug fixes
- [ ] Performance optimization
- [ ] App store preparation
- [ ] Deployment

---

## 9. Recommendations

### Immediate Actions:
1. **Set up Firebase project**
   - Create Firebase project
   - Enable Authentication (Phone)
   - Create Firestore database
   - Set up Storage buckets
   - Configure Cloud Functions

2. **Choose state management**
   - Recommend: **Riverpod** (better Firebase integration, simpler)
   - Set up architecture early

3. **Design system**
   - Create color palette
   - Typography system
   - Component library
   - Responsive breakpoints

4. **Payment gateway setup**
   - Create Razorpay account
   - Get API keys
   - Set up webhook endpoints
   - Test payment flow

### Architecture Recommendations:
1. **Feature-based folder structure:**
   ```
   lib/
     features/
       auth/
       dashboard/
       logging/
       chat/
       subscription/
     shared/
       widgets/
       services/
       models/
       utils/
   ```

2. **Service layer pattern:**
   - Firebase service abstraction
   - Payment service
   - Health data service
   - Notification service

3. **Error handling:**
   - Global error handler
   - User-friendly error messages
   - Retry mechanisms
   - Offline error handling

### Security Considerations:
1. **Firestore Security Rules**
   - Strict read/write rules
   - Role-based access
   - Data validation

2. **Payment Security**
   - Never store card details
   - Use secure payment tokens
   - Verify payments server-side

3. **Health Data Privacy**
   - HIPAA considerations (if applicable)
   - Data encryption
   - User consent management

---

## 10. Success Metrics

### User Engagement:
- Daily active users (DAU)
- Task completion rate
- Adherence score average
- Chat message frequency

### Business Metrics:
- Conversion rate (signup → payment)
- Subscription retention
- Revenue per user
- Coach utilization rate

### Technical Metrics:
- App crash rate
- API response times
- Image upload success rate
- Push notification delivery rate

---

## 11. Next Steps

1. **Review this analysis** with stakeholders
2. **Set up Firebase project** and configure services
3. **Create detailed database schema** with all fields
4. **Design UI/UX** in Figma
5. **Set up development environment** with proper architecture
6. **Begin Phase 1** implementation

---

## Questions to Clarify:

1. **Coach Dashboard Platform**: Flutter Web or separate web app?
2. **Video Upload**: Required immediately or Phase 2?
3. **Multi-language Support**: Which languages initially?
4. **Coach Assignment**: Manual only or AI-assisted matching?
5. **Subscription Pricing**: Exact amounts for each package?
6. **Medical Reports**: Required or optional?
7. **SOS Feature**: What happens after alert? Auto-call coach?

---

**Document Created**: December 12, 2024
**Version**: 1.0
**Status**: Ready for Development Planning

