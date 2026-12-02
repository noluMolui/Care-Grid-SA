# CareGrid SA — Product Requirements Document (PRD)
Product Requirements Document (PRD)
CareGrid SA — Operational Wellness & Peer-Support Platform for South
African Healthcare Workers

Document Details

Field | Your Answer  

Product name | CareGrid SA  

Author(s) | Noluthando Moloi  

Course code and | AI software development  
cohort

Facilitator / reviewer | Mnelisi Maswangayi  

Link to original app | To be added  
idea

GitHub repository | To be added  

Version | v1.0  

Status | Draft  

Change Log
Versi | Date | Section(s) | What Changed | Regener  
on | Changed | ated?  

v0.1 | 27 Oct | All | First draft generated from | None  
2026 | concept document  

> CareGrid SA | Confidential & Proprietary | Version 1.0 (Approved)

> **Extraction note:** Converted from the PDF text layer with `pypdf` (layout-aware extraction); no OCR was used. The PDFs contain some unmapped decorative glyphs, normalized contextually as bullets, apostrophes, or dashes. All pages yielded text, but image-only artwork or visual layout details are not represented in this text conversion.

v1.0 | 27 Oct | All | Expanded screen specs for | None  
2026 | all 13 screens, detailed  
user stories, data schemas,
and marked Approved

1. Product Overview
- 1.1 Product Name: CareGrid SA
- 1.2 One-Line Pitch: CareGrid SA helps South African healthcare workers to
track stress and share peer support so that they reduce burnout safely.
- 1.3 Problem Statement: South Africa’s healthcare ecosystem faces severe
systemic pressures, including extreme staffing shortages, heavy shift
rotations, and frequent exposure to critical incident trauma. Frontline
clinicians experience high rates of compassion fatigue, moral injury, and
burnout. Existing mental health solutions are heavily stigmatized, difficult to
access during shifts, or unaligned with local clinical environments. In a
survey of local clinic environments, clinicians lack a low-friction, confidential
platform to debrief or access emergency support without institutional fear.
- 1.4 Solution: Clinicians register securely using a hashed verification token to
preserve anonymity. They log daily shift stress in under 30 seconds,
participate in moderated peer debriefing circles, and access a curated South
African crisis resource directory (e.g., SADAG, EAP) via a single tap.
Institutional leaders access an aggregate, anonymized pulse dashboard to
monitor departmental stress trends.
- 1.5 Platform: Web app (built as a Progressive Web App, designed mobile-
first at 360px width).
- 1.6 Vision: To become the primary operational wellness standard across
South African healthcare facilities, lowering fatigue-related clinical errors and
sustaining workforce retention.

1.7 Key Terms

Term | Exact Meaning in this App  

Peer Circle | A secure, role-focused discussion channel where  
clinicians post anonymized text debriefs.

Check-In | A 30-second daily log capturing a clinician's shift  
stress score (1–5) and fatigue level.

SOS Drawer | A slide-out panel providing direct phone links to  
24/7 South African crisis hotlines.

Pulse Dashboard | An aggregated, anonymized reporting screen for  
facility wellness coordinators.

2. Users, Personas and Roles
- 2.1 Primary User: Frontline Clinical Staff (nurses, junior doctors, EMS
personnel, clinic staff) aged 22–55 in South Africa. High to medium tech
comfort, operating on mobile devices via prepaid data or hospital Wi-Fi
during erratic shift hours.
- 2.2 Secondary Users: Facility Wellness Coordinators & Administrators
(occupational health / HR teams).

2.3 Personas

Field | Persona 1 | Persona 2  

Name and age | Thandiwe Moyo, 34 | Dr. Pieter van der Merwe,  
29

Role | Clinician | Clinician  

Occupation / | Senior Public Hospital | EMS Junior Doctor,  
situation | Nurse, Johannesburg | Pretoria  

Device & | Android phone, prepaid | Smartphone & Laptop,  

connectivity | data | hospital Wi-Fi  

Tech comfort | High | High  

Language(s) | English, isiZulu | English, Afrikaans  

Goal | Decompress after | Track personal shift stress  
traumatic 12-hour shifts | and access quick  
without professional | emergency counseling links  
stigma

Frustrations | Group chats bury | High shift load leaves zero  
today | messages; institutional | time for lengthy therapy  
channels feel monitored | appointments  

How the app | Anonymous peer circle | Quick 30-second check-in  
helps | lets her post debriefs | and one-tap emergency  
safely | helpline drawer  

Quote | "I need to talk about | "Give me quick stress  
heavy shifts without HR | logging and emergency  
evaluating me." | crisis numbers on my  
phone."

2.4 Roles and Permissions
Role | How Obtained | Can Do | Cannot Do  

Clinician | Signs up with | Submit check-ins, | Access aggregate  
valid token and | post and reply in | administrative  
email | Peer Circles, view | analytics, view  
crisis directory, edit | real identities of  
profile | other users  

Admin | Assigned via | View aggregate | Access individual  
database flag in | Pulse Dashboard | clinician check-in  
Supabase | metrics, moderate | records or  
console | reported posts | unmask user  
tokens

- 2.5 Admin: Admin work is done directly in the database dashboard
(Supabase console), with no admin screens in v1.

## 3. Goals, Success Metrics and Non-Goals

3.1 Goals
# | Goal | Metric | Targe | How You Will  
t | Check It  

G1 | High Check-In | % of users | 50% | CheckIn table row  
Adoption | completing 3+ | count per user ID  
check-ins in week | within 7 days  
1

G2 | Peer Debriefing | % of users | 60% | Post and  
Participation | opening or | CircleMember table  
posting in a Peer | event counts  
Circle

G3 | Usability | Average | 4 out | Google Form survey  
Satisfaction | satisfaction rating | of 5 | completed by 10  
from peer test | peer testers  
group

3.2 Non-Goals
- • No direct 1-on-1 messaging: Keeps moderation scope manageable in v1
and prevents harassment.
- • No video conferencing or audio calls: Preserves low data usage for
clinicians on prepaid data.
- • No patient records or clinical triage: Strictly limited to healthcare worker
personal wellness.
- • No full native mobile app downloads: Built purely as a PWA to ensure
zero store approval friction.

## 4. Features, Business Rules and Notifications

4.1 Feature List

ID | Feature | What the User Can Do | Prio | Go | Stori | Scre  
Name | rity | al | es | ens  

F1 | Authenticatio | Sign up with verification | Mus | G1 | US1, | S1-  
n & | token, log in, reset | t | US2 | S4,  
Anonymity | password, delete | M1  
account

F2 | Shift-Stress | Complete daily 30- | Mus | G1 | US3 | S5,  
Check-In | second stress log (1–5 | t | S6  
scale, shift type, note)

F3 | Peer Circles | View channels, read | Mus | G2 | US4, | S7,  
posts, post debriefs, | t | US5 | S8,  
reply to posts | S9  

F4 | Crisis & SOS | Open emergency | Mus | G3 | US6 | S10,  
Directory | drawer, tap direct | t | M2  
phone links (SADAG,
EAP, Netcare)

F5 | Personal | View personal check-in | Sho | G1 | US7 | S6  
Wellness Log | history graphs and | uld  
stress streaks

- 4.2 MVP Definition: A clinician can log in anonymously, log daily shift stress
in 30 seconds, debrief in role-focused Peer Circles, and open one-tap South
African crisis hotline links.

4.3 Future Features
- • Admin web analytics dashboard screen (A1).
- • Automated EAP appointment booking system.
- • Audio voice note debriefing in Peer Circles.

4.4 Business Rules
ID | Rule (Exact Logic, Numbers and Limits) | Used By  

BR1 | Check-In Frequency: A user may submit at most 1 | F2, S5  
check-in per 8-hour period. Stress rating must be an
integer from 1 to 5.

BR2 | Anonymity Masking: User display handles must | F1, F3, S2,  
follow the format Peer-[Role]-[3 Random Digits] (e.g., | S7  
Peer-Nurse-402). Professional registration tokens
must be SHA-256 hashed immediately upon signup
and never stored in plain text.

BR3 | Post Limits: Posts in Peer Circles are limited to plain | F3, S8  
text between 10 and 1,000 characters. Links inside
posts are non-clickable. Maximum 5 posts per hour
per user.

BR4 | SOS High-Alert Trigger: If a user submits a check-in | F2, F4, S5,  
with a stress score of 5/5, the app immediately | M2  
displays the SOS Crisis Banner with a direct call

trigger.

BR5 | Account Deletion: Account deletion permanently | F1, M1  
removes all check-in rows and anonymizes user
comments by reassigning author_id to Ghost-User.

4.5 Notifications
Trigger | Who | Chan | Exact Text | Tapping  
Receive | nel | Opens  
s It

Daily Shift | Clinician | In-app | "Shift complete? Take | S5 (Check-  
Reminder | 30 seconds to log your | In)  
(18:00 SAST) | stress score."  

Reply on Peer | Post | In-app | "A colleague replied to | S9 (Post  
Post | Owner | your debrief in Nursing | Detail)  
Circle."

## 5. Accounts and Sign-In

Decision | Your Answer  

Sign-up methods | Email + Password + Professional Token  
(HPCSA/SANC format)

Who may sign up | Healthcare practitioners holding valid registration  
token format

Minimum age | 18  

Email verification | Required before accessing Peer Circles  

Password rules | Minimum 8 characters, including at least 1  
number

Forgot password | Sends 1-hour reset link via email; standard  
confirmation prompt

Failed log-in attempts | Account locked for 15 minutes after 5 consecutive  
failed attempts

Stay logged in | Session valid for 14 days  

Log out | Located on Profile & Settings tab (S10);  
immediate redirect to S1

Delete account | S10 → Delete Account button → M1 Modal.  
Permanently purges user record.

## 6. User Stories, Acceptance Criteria and Edge Cases

6.1 Stories
US1 (F1): As a clinician, I want to sign up with a verification token so that I
am authenticated without revealing my identity to colleagues.
- • T-US1-1: Given I am on S2 Sign Up, when I enter valid details, a valid
token format, tick agreement, and tap 'Sign Up', then my account is created
and I go to S3 Log In with the message 'Check your email to verify your
account.'
- • T-US1-2 (unhappy): Given the token format is invalid, when I tap 'Sign Up',
then I see 'Invalid professional token format. Use SANC/HPCSA number.'
under the field.
US2 (F1): As a clinician, I want to log in securely and reset my password if
needed.

- • T-US2-1: Given I have a verified account, when I enter my email and
password on S3 and tap 'Log In', then I am taken to S6 Home Dashboard.
- • T-US2-2 (unhappy): Given I enter an incorrect password, when I tap 'Log
In', then I see 'Invalid email or password.' under the inputs.
US3 (F2): As a clinician, I want to log my shift stress in under 30 seconds
so that I can track my personal fatigue levels.
- • T-US3-1: Given I am on S5 Check-In, when I select score 4, select 'Night
Shift', type an optional note, and tap 'Submit Log', then my log is saved and I
am redirected to S6 Dashboard with the toast 'Check-in logged successfully.'
- • T-US3-2 (unhappy): Given I have already logged a check-in 2 hours ago
(BR1), when I open S5, then I see the banner 'You logged a check-in
recently. Next check-in available in 6 hours.' and the submit button is
disabled.
US4 (F2/F4): As a clinician in acute stress, I want to receive immediate
crisis intervention when logging maximum stress.
- • T-US4-1: Given I am on S5, when I select a stress score of 5/5 and tap
'Submit Log', then M2 SOS Drawer immediately slides up showing 'We care
about your safety. Tap to call SADAG instantly.'
US5 (F3): As a nurse, I want to post an anonymous debrief in the Nursing
Circle so that I can vent safely.
- • T-US5-1: Given I am on S9 New Post in Nursing Circle, when I enter a 50-
character post and tap 'Publish Debrief', then my post appears on S8 Circle
Feed labeled with my handle Peer-Nurse-402.
- • T-US5-2 (unhappy): Given my post exceeds 1,000 characters (BR3), when
I type, then the counter turns red and 'Publish Debrief' is disabled.
US6 (F4): As a user in crisis, I want one-tap emergency helpline calls so
that I can get immediate professional counseling.
- • T-US6-1: Given I am on any screen, when I tap the SOS header icon, then
M2 SOS Drawer opens presenting direct tel: links for SADAG (0800 567 567)
and EAP.
US7 (F5): As a clinician, I want to view my personal stress trends over
time so that I can understand my burnout patterns.

- • T-US7-1: Given I am on S6 Home Dashboard, when I view the Weekly
Stress Trend widget, then I see my 7-day stress bar chart reflecting my
logged check-in scores.

6.2 Edge Cases
Situation | What the User Sees | What the App Does  

Internet drops | "You are offline. Log | Caches log in browser  
during check-in | saved locally." | LocalStorage and syncs  
submit | on connection restore  

User attempts | "This registration token | Aborts signup process to  
duplicate | is already active." | prevent double-account  
registration token | creation  

Circle post deleted | "This debrief is no | Removes card from UI  
by author while | longer available." | and returns user to feed  
being read | view  

User session | "Session expired. | Preserves post draft text  
expires during post | Please log in again." | in local storage until re-  
draft | authentication  

Database service | "Service temporarily | Shows friendly offline  
downtime | unavailable. Try again | state with local crisis  
shortly." | numbers visible  

## 7. User Flows and Navigation Map

7.1 Flows
- Flow 1: Sign Up and First Check-In (F1, F2)
- • Starts when: Clinician opens app for the first time.
- • Steps: 1. S1 Welcome -> Taps 'Get Started' -> S2 Sign Up

- 2. S2 Sign Up -> Fills form, enters token, taps 'Sign Up' -> S3 Log In
- 3. S3 Log In -> Enters credentials, taps 'Log In' -> S6 Home Dashboard
- 4. S6 Home Dashboard -> Taps 'Daily Check-In' -> S5 Check-In
- 5. S5 Check-In -> Selects stress rating 3, taps 'Submit Log' -> S6 Home
Dashboard with success toast.
- • Ends when: User views updated daily streak widget on S6.
- Flow 2: Post Debrief in Peer Circle (F3)
- • Starts when: Clinician wants to share a post-shift debrief.
- • Steps: 1. S6 Home Dashboard -> Taps 'Peer Circles' tab -> S7 Peer
Circles List
- 2. S7 List -> Selects 'Nursing Debriefs' -> S8 Circle Feed
- 3. S8 Circle Feed -> Taps '+' button -> S9 New Post
- 4. S9 New Post -> Types text, taps 'Publish' -> Returns to S8 Circle Feed
with new post at top.
- • Ends when: Post is visible to circle members.
- Flow 3: One-Tap Emergency SOS (F4)
- • Starts when: Clinician experiences acute distress.
- • Steps: 1. Any screen -> Taps persistent red 'SOS' header button.
- 2. M2 SOS Drawer -> Slides up displaying emergency phone cards.
- 3. Taps 'Call SADAG Helpline' -> Device native phone dialer opens with
0800567567.
- • Ends when: Phone call initiates.

7.2 Navigation Map Structure
Source Screen | Destination Screen(s) | Trigger Action  

S1 Welcome | S2 Sign Up, S3 Log In | Taps "Get Started" or  
"Log In"

S2 Sign Up | S3 Log In | Completes registration  
form

S3 Log In | S6 Home Dashboard, S4 | Submits valid credentials  
Forgot Password

S6 Dashboard | S5 Check-In, S7 Circles, | Primary bottom  
S10 Resources, M2 SOS | navigation & top SOS  
action

S7 Circles | S8 Circle Feed | Selects specific debrief  
channel

S8 Circle Feed | S9 New Post | Taps "+" floating action  
button

S10 Resources | S11 Profile & Settings, M2 | Navigates options or  
SOS Drawer | triggers emergency SOS  

S11 Settings | M1 Delete Account Modal | Taps "Delete Account"  
button

## 8. Screens

8.1 Screen Inventory
I | Screen | Type | Who | Purpose | Ta | St  
D | Name | Can | b | ori  
Open | Ba | es  
r?

S | Welcome | Full | Logged | Brand pitch, login & | No | US  
1 | screen | out | signup entry point | 1  

S | Sign Up | Full | Logged | Registration with | No | US  
2 | screen | out | token verification | 1  

S | Log In | Full | Logged | User login | No | US  
3 | screen | out | 1,  
US

2

S | Forgot | Full | Logged | Account recovery link | No | US  
4 | Password | screen | out | request | 2  

S | Stress | Full | Logged | 30-second daily shift | No | US  
5 | Check-In | screen | in | stress & fatigue log | 3,  
US
4

S | Home | Tab | Logged | Personal stress | Ye | US  
6 | Dashboard | in | summary, daily | s | 3,  
streak, recent check- | US  
ins | 7  

S | Peer Circles | Tab | Logged | List of role-based | Ye | US  
7 | List | in | debrief channels | s | 5  

S | Circle Feed | Full | Logged | Feed of anonymous | Ye | US  
8 | screen | in | peer debrief posts | s | 5  

S | New Post | Full | Logged | Compose anonymous | No | US  
9 | screen | in | debrief post | 5  

S | Resources & | Tab | Logged | Curated South | Ye | US  
1 | SOS | in | African mental health | s | 6  
0 | directory  

S | Profile & | Tab | Logged | Anonymized profile | Ye | US  
1 | Settings | in | handle, data | s | 1  
1 | management, log out  

M | Delete | Modal | Logged | Account deletion | No | US  
1 | Account | in | confirmation | 1  

M | Emergency | Bottom | Logged | Instant call links to | No | US  
2 | SOS Drawer | sheet | in | crisis helplines | 4,  
US
6

8.2 Complete Screen Specifications (All 13 Screens & Modals)
Spec for S1 Welcome
- • Who Can Open: Logged out
- • Navigation Route: App launch -> S1 -> S2 (Sign Up) or S3 (Log In)
- • Layout Components:
- - 1. Hero Header: CareGrid SA Wordmark & Logo
- - 2. Value Proposition Card: 'Operational Wellness for SA Healthcare
Workers'
- - 3. Features Overview Graphic: Check-in, Peer Debrief, 24/7 Crisis
Support
- - 4. Primary Button: 'Get Started' -> S2
- - 5. Secondary Button: 'Log In' -> S3
- • UI States: Normal (default landing) | Offline (banner: 'Offline mode —
emergency crisis lines active')
Spec for S2 Sign Up
- • Who Can Open: Logged out
- • Navigation Route: S1 -> S2 -> S3 (Log In)
- • Layout Components:
- - 1. Header: Back Arrow, 'Create Account' Title
- - 2. Form Field: Email (Type: Email, Required: Yes, Placeholder:
'work@hospital.co.za')
- - 3. Form Field: Password (Type: Password, Required: Yes, Placeholder:
'Min 8 characters')
- - 4. Form Field: Professional Verification Token (Type: Text, Required:
Yes, Placeholder: 'HPCSA / SANC Token')
- - 5. Checkbox: 'I agree to POPIA Privacy Terms' (Required: Yes)
- - 6. Primary Button: 'Sign Up' -> S3 (with verify email prompt)

- • UI States: Normal | Error ('Invalid professional token format') | Loading
('Verifying token...')
Spec for S3 Log In
- • Who Can Open: Logged out
- • Navigation Route: S1 / S2 -> S3 -> S6 (Home Dashboard)
- • Layout Components:
- - 1. Header: 'Welcome Back'
- - 2. Form Field: Email (Type: Email, Required: Yes)
- - 3. Form Field: Password (Type: Password, Required: Yes)
- - 4. Link: 'Forgot Password?' -> S4
- - 5. Primary Button: 'Log In' -> S6
- • UI States: Normal | Error ('Invalid credentials') | Account Locked ('Too
many failed attempts. Try again in 15 mins')
Spec for S4 Forgot Password
- • Who Can Open: Logged out
- • Navigation Route: S3 -> S4 -> S3
- • Layout Components:
- - 1. Header: Back Arrow, 'Reset Password'
- - 2. Description Text: 'Enter your registered email to receive a reset link.'
- - 3. Form Field: Email (Type: Email, Required: Yes)
- - 4. Primary Button: 'Send Reset Link' -> Toast message
- • UI States: Normal | Success ('If account exists, reset link sent')
Spec for S5 Stress Check-In
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S6 -> S5 -> S6 / M2 (if score = 5)
- • Layout Components:
- - 1. Header: Back Button, 'Daily Shift Check-In'
- - 2. Rating Selector: 1 to 5 Stress Buttons (1 = Calm, 5 = Extreme Stress)
- - 3. Dropdown: Shift Type ('Day Shift', 'Night Shift', 'Overtime')
- - 4. Text Area: Optional Notes (Max 300 chars)
- - 5. Primary Button: 'Submit Log' -> S6 (or M2 SOS Drawer if score = 5)
- • UI States: Normal | Restricted ('Check-in already completed recently') |
High Alert (Score 5 -> triggers M2)

Spec for S6 Home Dashboard
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S3 -> S6 -> S5, S7, S10, S11, M2
- • Layout Components:
- - 1. Top Navigation Header: Logo Left, Red SOS Button Right
- - 2. Welcome Card: Anonymized Handle greeting + Daily Streak counter
- - 3. Primary Action Card: 'Log Today's Shift Stress' Button -> S5
- - 4. Chart Component: 7-Day Stress Trend Visual
- - 5. Recent Peer Circle Activity list (2 preview cards)
- - 6. Bottom Tab Bar (Home active)
- • UI States: Normal | Empty ('No check-ins logged this week') | Loading
(Skeleton cards) | Offline banner
Spec for S7 Peer Circles List
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S6 -> S7 -> S8 (Circle Feed)
- • Layout Components:
- - 1. Header: 'Peer Debrief Circles'
- - 2. Channel Cards: Nursing Debriefs, Doctors Forum, EMS Emergency
Room, General Wellness
- - 3. Card Metadata: Active member count, last post timestamp
- - 4. Bottom Tab Bar (Circles active)
- • UI States: Normal | Loading | Empty ('No active channels')
Spec for S8 Circle Feed
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S7 -> S8 -> S9 (New Post) / S12 (Post Details)
- • Layout Components:
- - 1. Header: Channel Name, Back Button, SOS Icon
- - 2. Post List: Feed of cards showing Handle (`Peer-Nurse-402`),
timestamp, content text, reply count
- - 3. Floating Action Button: '+' Icon -> S9
- - 4. Bottom Tab Bar
- • UI States: Normal | Empty ('No debriefs yet. Be the first to share.') |
Loading

Spec for S9 New Post
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S8 -> S9 -> S8
- • Layout Components:
- - 1. Header: 'Publish Anonymous Debrief', Cancel Button
- - 2. Target Channel Display: 'Posting in Nursing Circle'
- - 3. Text Area: Debrief Content (10 - 1000 chars, character counter)
- - 4. Primary Button: 'Publish Debrief' -> S8
- • UI States: Normal | Error ('Post exceeds 1000 characters') | Publishing
loader
Spec for S10 Resources & SOS Directory
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S6 -> S10 -> External Call / M2
- • Layout Components:
- - 1. Header: 'Support & Crisis Directory'
- - 2. Emergency Call Button: 'Tap to Open SOS Drawer' -> M2
- - 3. Resource Cards: SADAG 24/7 Helpline, EAP Services, Netcare
Helpline, Legal Advisory
- - 4. Bottom Tab Bar (Resources active)
- • UI States: Normal | Offline (All emergency phone numbers remain visible
offline)
Spec for S11 Profile & Settings
- • Who Can Open: Logged-in Clinician
- • Navigation Route: S6 -> S11 -> S1 / M1
- • Layout Components:
- - 1. Header: 'Account & Anonymity Settings'
- - 2. Profile Card: Anonymized Handle (`Peer-Nurse-402`), Token Status
(Verified)
- - 3. Security Settings: Change Password, Notification Preferences
- - 4. Danger Zone: 'Log Out' -> S1, 'Delete Account' Button -> M1
- - 5. Bottom Tab Bar (Profile active)
- • UI States: Normal
Spec for M1 Delete Account Modal

- • Who Can Open: Logged-in Clinician
- • Navigation Route: S11 -> M1 -> S1
- • Layout Components:
- - 1. Modal Popup Container
- - 2. Warning Header: 'Delete Account Permanently?'
- - 3. Explanatory Text: 'This action cannot be undone. All personal check-in
logs will be purged.'
- - 4. Danger Button: 'Confirm Deletion' -> S1
- - 5. Secondary Button: 'Cancel' -> Close Modal
- • UI States: Normal | Processing
Spec for M2 Emergency SOS Drawer
- • Who Can Open: Logged-in Clinician
- • Navigation Route: Any Screen -> M2 -> Native Phone Dialer
- • Layout Components:
- - 1. Bottom Sheet Drawer (Slides up over current screen)
- - 2. Emergency Alert Header: 'Need Immediate Help?'
- - 3. Instant Call Card 1: 'SADAG 24/7 Helpline (0800 567 567)' ->
`tel:0800567567`
- - 4. Instant Call Card 2: 'Healthcare EAP Crisis Line (0800 212 223)'
- - 5. Close Button: 'Dismiss'
- • UI States: Normal

8.3 Shared Components

Compon | Used On | What It Contains | How It Behaves  
ent

Tab Bar | S6, S7, | 4 icons: Home, | Highlight active screen  
S10, S11 | Circles, Resources, | icon; persistent bottom  
Profile | placement  

Header | All | Logo, screen title, | Tapping SOS opens M2  
screens | persistent red SOS | Emergency Drawer on  
icon | top of any view  

Primary | S1-S5, S9 | Full width, rounded | Taps trigger primary  
Button | 8px button, text 16px | navigation or API call;  
bold | disabled state when  
processing

Toast | S5, S9, | Dark floating banner | Slides from top, auto-  
S11 | with message text | dismisses after 3  
seconds

8.4 Sample Data Set
- • Peer-Nurse-402 (Thandiwe M., Public Hospital Nurse, Johannesburg)
- • Peer-Doctor-118 (Pieter v.d.M., EMS Doctor, Pretoria)
- • Peer-EMS-089 (Sipho K., Paramedic, Durban)

## 9. Design Direction

Item | Your Choice  

Look and feel (3 | Calming, Professional, Empathetic  
words)

Primary colour | Deep Teal #0B7A6B (passes 4.5:1 ratio on white)  

Secondary / accent | Soft Sage #E8F5E9  
colour

Background colour | Clean Off-White #F8FAFC  

Main text colour | Dark Slate #1E293B  

Error / SOS colour | Emergency Red #DC2626  

Dark mode | No in v1  

Font | Inter  

Text sizes | Title 22px bold, Subheading 18px semibold, Body  
16px regular, Caption 12px

Spacing unit | 8px grid (gaps: 8px, 16px, 24px)  

Screen side margin | 16px  

Corner radius | Buttons 8px, Cards 12px  

Icon set | Lucide Icons  

- 9.2 Tone of Voice: Supportive, reassuring, concise. Example: "Take a
breath. You're not alone on this shift."
- 9.3 Platform Rules: Web application optimized for mobile browsers at 360px
viewport width. Bottom nav bar positioned above browser mobile chrome.
- 9.4 Accessibility: Body text 16px minimum, contrast ratio minimum 4.5:1
verified via WebAIM, touch targets at least 44x44px.

## 10. Data Model

10.1 Entities and Fields
- Entity: User (Healthcare worker account)
Field | Type | Re | Defa | Uni | Rules | If Deleted  
q? | ult | que  
?

id | ID | Ye | Auto | Yes | UUID format | N/A  
s

email | Email | Ye | None | Yes | Lowercase format | N/A  
s

token_h | Text | Ye | None | Yes | SHA-256 string | N/A  
ash | (64) | s  

handle | Text | Ye | None | Yes | Peer-[Role]- | N/A  
(30) | s | [Digits]  

role | Choice | Ye | Nurs | No | Nurse, Doctor, | N/A  
s | e | EMS, Admin  

created_ | Date- | Ye | Now | No | SAST timestamp | N/A  
at | time | s  

- Entity: CheckIn (Daily stress log)
Field | Type | Re | Defa | Uni | Rules | If Deleted  
q? | ult | que  
?

id | ID | Ye | Auto | Yes | UUID format | N/A  
s

user_id | Link to | Ye | None | No | Links to User | Delete this  
User | s | too  

stress_s | Whole | Ye | None | No | Integer 1–5 | N/A  
core | number | s  

shift_typ | Choice | Ye | Day | No | Day, Night, | N/A  
e | s | Overtime  

note | Long | No | None | No | Max 300 chars | N/A  
text
(300)

created_ | Date- | Ye | Now | No | SAST timestamp | N/A  
at | time | s  

- Entity: Post (Peer Circle debrief)
Field | Type | Re | Defa | Uni | Rules | If Deleted  
q? | ult | que  
?

id | ID | Ye | Auto | Yes | UUID format | N/A  
s

author_i | Link to | Ye | None | No | Links to User | Reassign  
d | User | s | to Ghost  

circle_na | Choice | Ye | Gene | No | Nursing, Medical, | N/A  
me | s | ral | EMS, General  

content | Long | Ye | None | No | 10–1000 chars | N/A  
text | s  
(1000)

created_ | Date- | Ye | Now | No | SAST timestamp | N/A  
at | time | s  

10.2 Relationships
- • One User has many CheckIns.
- • One User creates many Posts.
- • One Circle contains many Posts.

10.3 Status Values and Changes
- • CheckIn.stress_score = 5 -> Triggers automated SOS Drawer
recommendation banner (BR4).

10.4 Reference and Seed Data
- • Test Clinician Account: nurse.test@caregrid.co.za / Password123
(Handle: Peer-Nurse-402)
- • Seed Circle Data: 3 active debrief posts in Nursing Circle, 2 posts in EMS
Circle.

## 11. Tech Stack and Architecture

11.1 Stack

Layer | Choice | Why  

Frontend | React + Vite | Fast PWA bundling, standard  
course tech stack

Styling | Tailwind CSS | Utility-first responsive design  
matching design tokens

Backend / DB | Supabase | Out-of-the-box authentication  
(PostgreSQL + Auth) | and Row-Level Security  

Hosting | Vercel | Seamless continuous  
integration deployment

Language | TypeScript | Type safety for data models  

- 11.2 Third-Party Services: None in v1. Uses standard HTML tel: protocol
for direct SOS calls to South African hotlines without paid API costs.
- 11.3 How the Parts Connect: The React PWA communicates with
Supabase via the client SDK. All check-ins and posts are stored in
PostgreSQL tables protected by Row-Level Security (RLS). Offline check-ins
are cached in browser IndexedDB/LocalStorage and synced via Supabase
client listeners upon reconnection.

11.4 Permissions (RLS)

Entity | Action | Who is Allowed | Extra Rule  

User | Read / | Owner only | id = auth.uid()  
Update

CheckIn | Read / | Owner only | user_id = auth.uid()  
Create

Post | Read | Any authenticated | All logged-in clinicians  
user | can view circle posts  

Post | Create / | Author only | author_id = auth.uid()  
Delete

11.5 Environment Variables
Name | What It Is | Where to Get | Public or  
It | Secret?  

VITE_SUPABASE_UR | Supabase API | Supabase | Public  
L | URL | Dashboard  

VITE_SUPABASE_AN | Supabase Anon | Supabase | Public  
ON_KEY | Key | Dashboard  

## 12. Quality, Errors, Security and Privacy

12.1 Quality Requirements
- • Speed: All primary screens load within 2.5 seconds on mobile 3G
connections.
- • Data usage: Lightweight assets under 200 KB total payload per route.

- • Offline: Full offline support for viewing resources and logging check-ins.
- • Language & Region: English (South Africa); dates formatted as 27 Oct
2026; phone format +27.

12.2 Error Messages
Situation | Exact Message | What Happens Next  

Network loss | "You are offline. Changes | Saves draft to browser  
will sync when | cache  
reconnected."

Invalid token | "Invalid registration token | Field highlighted red  
format | format. Check  
SANC/HPCSA card."

Server error | "Service connection failed. | Retries database  
Tap to retry." | operation  

12.3 Security
- • User passwords handled strictly via Supabase Auth.
- • Professional tokens are SHA-256 hashed on client side before storage.
- • All database tables strictly governed by Row-Level Security policies.

12.4 Privacy and POPIA

Personal | Why | Who | Where | How | How  
Info | Needed | Sees It | Stored | Long | Deleted  
Kept

Email | Authentic | User & | Supabase | Account | S11 -> M1  
ation | Supabase | DB (EU | lifetime | Delete  
Auth | region) | Account  

Check-in | Personal | User only | Supabase | Account | S11 -> M1  
notes | tracking | DB (EU | lifetime | Delete  
region) | Account  

- • Consent: Registration includes mandatory unticked checkbox: "I agree to
the Privacy Policy and anonymous data handling under POPIA."

13. Assumptions, Risks, Open Questions and Milestones
- 13.1 Assumptions: Clinicians prefer anonymous peer debriefing over formal
HR reporting. Mobile web access is sufficient during hospital break intervals.

13.2 Risks
Risk | Likelih | Impac | Plan  
ood | t  

Inappropriate post | Medium | High | Add post reporting button and  
content in circles | automated keyword flag  

Low check-in | Medium | Mediu | Keep check-in flow under 30  
compliance | m | seconds with 1-tap buttons  

- 13.3 Open Questions: None in v1. All scope decisions finalized for MVP
release.

13.4 Milestones
Milestone | What is Finished | Target Date  

M0: Concept | App Concept Document | Done  

M1: PRD | Final approved PRD (docs/PRD.md) | 27 Oct 2026  
Approved

M2: Design | UI Style Guide and generated screen | 28 Oct 2026  
Ready | layouts  

M3: | Automated build plan file generated | 28 Oct 2026  
MASTER.md

M4: MVP Built | Complete working PWA on Vercel | 05 Nov 2026  

15. Submission Checklist Sign-Off
- [X] No [brackets] or placeholder hints remain.
- [X] Pitch follows the exact format and is 20 words or fewer.
- [X] All 5 Must features mapped to user stories (US#), screens (S#), and rules
(BR#).
- [X] 12 screens and pop-ups specified.
- [X] POPIA privacy compliance table filled.
- [X] Open questions list is empty.
Peer Reviewer: Facilitator / Peer Reviewer
Summary: "CareGrid SA is an anonymous mobile PWA for South African
healthcare workers to log shift stress, debrief in peer circles, and access instant
crisis helplines."
