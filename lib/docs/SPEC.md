PROJECT
FoodShare is a Flutter Android app. Donors (restaurants, marriage halls,
households) give food, clothes and essentials to verified NGOs. Volunteers
do pickup and delivery. Roles: Donor, NGO, Volunteer.

SCOPE NOW: local only. No Firebase, no backend, no internet calls, no API keys.

PACKAGES (do not add others without asking me)
flutter_riverpod, go_router, sqflite, path, path_provider,
shared_preferences, image_picker, crypto, intl.

STRUCTURE
lib/core: theme, tokens, strings, widgets, router, db
lib/features/{auth,donor,ngo,volunteer,common}/{data,presentation}
Screens never call the database directly. They use repository classes
(for example DonationRepository) that use sqflite inside, so a cloud
version can replace them later.

DESIGN (calm blue, bold headings and bold key numbers)
background #E8EEF5, phone surface #FBFCFE, card #EDF2F9, primary #1F4E8C,
text #141F33, muted text #536178, input bg #F3F6FB, input border #D3DCEA,
progress track #D6E0EE, urgent chip bg #FBE8C9 with text #6B3F06,
chip bg #DBE6F6 with text #17386B.
Large rounded corners (cards 16, buttons 14, inputs 14). Headings weight
800, buttons weight 800, numbers in progress bars weight 800.
Font: use the default font for now. Put all colors in lib/core/tokens.dart
and build ThemeData from them. Never hard-code colors in widgets.

RULES
- Work only on the phase I name. Do not touch other features.
- Do not rewrite or reformat files you do not need to change.
- Put all UI text in lib/core/strings.dart (needed for Urdu later).
- Every list needs an empty state. Every screen needs loading and error states.
- Tap targets at least 44 px. Icon buttons need labels.
- After each phase run flutter analyze and fix every issue.

CORE FLOW
Donor posts a donation, the app ranks nearby verified NGOs, the NGO accepts
or declines, a volunteer is assigned (NGO assigns or volunteer accepts from
the feed), then status moves: posted, accepted, volunteer_assigned,
picked_up, delivered. The volunteer adds a delivery photo. Every status
change adds a notification row.

BUSINESS RULES
- Matching score uses distance, current NGO need, food expiry, NGO capacity.
- Cooked food needs a pickup-before time and a food-safety checkbox.
  Show an expiry countdown. Hide expired donations.
- The donor's exact address is shown to NGO and volunteer only after the
  NGO accepts.
- NGO status: pending, verified, rejected. Only verified NGOs can publish
  needs or accept donations. In debug mode add an 'Approve NGO' button
  that replaces the admin panel.
- Money donations: no payments. Show the NGO's JazzCash, Easypaisa and bank
  details with a copy button.
- Auth is local: users in sqflite, salted SHA-256 password hash, session in
  shared_preferences. Settings has 'Switch account' so I can test all roles
  on one device.

DEMO DATA
Seed on first launch: 3 verified NGOs with active needs and progress,
2 volunteers, and a few donations in different statuses. Settings has
'Reset demo data'.