# SkillConnect User Guide

This guide describes the Flutter customer/professional app and staff browser console. The app’s exact labels can change between releases. For installation and development commands, use the root [README](../README.md). The offline demo is clearly labeled in the app and uses local sample data rather than the live marketplace.

If you only want to try the app, start with **Getting started**, then follow the section for your role. Words such as “quote” mean a price estimate; “booking” means a requested appointment.

## 1. User roles

- **Guest:** browse public professionals and reviews.
- **Customer:** discover providers, request quotes, book services, message, track, reschedule, report, and review completed work.
- **Professional:** maintain a business listing, services/areas, work portfolio, availability, quotes, bookings, promotions and business metrics.
- **Staff:** use `/admin/` in a browser with an administrator account to manage marketplace records and moderation.

## 2. Getting started

1. Install the supplied Android APK or run the app using the project setup guide.
2. In a debug/local build, set the API server in the Server connection screen if it is not using the default. For an Android emulator, the backend host is commonly `10.0.2.2`; physical devices use the computer’s reachable LAN address or a hosted HTTPS endpoint.
3. Confirm the backend is available at `/api/health/` if connection fails.
4. Choose customer or professional during account registration. Use a valid email and a strong password; do not reuse real credentials in demonstrations.
5. Sign in. In live mode, account actions use the configured backend. Choose the clearly marked offline demo only when a self-contained sample walkthrough is intended.

Release builds may lock the server URL to the configured production API and may disable demo controls. Use the setup/release documents for the build’s actual configuration.

## 3. Customer tasks

### Find and compare professionals

1. Open **Discover**.
2. Choose the service category and area; optionally enter a text query.
3. Apply rating, availability, or distance filters and choose a sort order.
4. Open a result to review its profile, service coverage, price estimate, portfolio and reviews.
5. Use the compare action for selected profiles where available.

Promoted profiles are labeled. Promotion affects visibility for a matching service-and-area search; it does not mean the service is guaranteed or endorsed by SkillConnect.

### Request a quotation

1. Open a professional profile and select the quote/request action.
2. Choose the service and area offered by that professional and describe the work clearly.
3. Submit while signed in.
4. Open **Activity** to read the private estimate and any messages.
5. If the professional revises the estimate, refresh and review the latest amount/terms before accepting.

### Book and manage a service

1. Create a booking from a provider profile or accept a quote and enter the appointment date/time, address and details.
2. The booking begins as pending while the professional responds.
3. In Activity, track pending/accepted/rejected/completed/cancelled status.
4. You can cancel a pending or accepted appointment. For an accepted future appointment, propose a new time; it changes only after the professional accepts.
5. Contact the other participant through the booking conversation or permitted call option.
6. After the work is completed, leave one rating from 1–5 and an optional written review.

The API enforces future time, provider coverage, availability, slot, overlap and permission rules. If a time conflicts, select another available appointment.

### Account, notifications and reports

Use **Account** to edit permitted personal details, manage password/recovery options, theme, and sign out. Check the notification inbox for booking and quote updates. Use report actions to flag a professional or issue for staff review.

## 4. Professional tasks

1. Open **My business** and complete the business name, description, skills/experience, starting price, categories and service areas.
2. Add portfolio examples and optional images. Uploads have type/size restrictions; only edit your own portfolio.
3. Set available/paused. Pausing prevents new requests but does not remove existing bookings.
4. Optionally publish calendar slots and require customers to choose a published time.
5. Open **Activity** to answer quote requests, message participants and manage bookings. Accept/reject pending work; mark accepted work completed after service.
6. Use rescheduling to propose a new time; the customer must accept it.
7. Open promotions to select a package, service category and area. Payment activation depends on configured checkout or staff confirmation.
8. Review business metrics and visible customer reviews.

The verification badge is controlled by staff. A professional cannot self-verify through profile editing.

## 5. Staff tasks

1. Sign in to `/admin/` using an account created/configured as staff.
2. Use the available sections to manage users, service categories, areas, promotion packages, professional verification, booking monitoring, review moderation, payment confirmation and user reports.
3. Apply only the staff role’s allowed actions; higher-level roles may have broader permission.
4. Do not share staff credentials or use production data for classroom testing.

A super admin can create another staff account from **Users → Create staff account** in the browser console. Enter a unique username, email, strong password, and the new account's role. The new staff member can then sign in at `/admin/`. Creating the first super admin on a new server still requires trusted server setup.

The admin console is a browser interface; it is not a separate native staff app.

## 6. Offline demo

Offline demo mode is intended for walkthroughs when no backend is available. It is labeled in the interface and stores its own example state on the device. Demo registrations, bookings, messages and reviews do not become live server records and do not sync later.

## 7. Troubleshooting

| Symptom | What to do |
| --- | --- |
| Cannot connect | Check backend/API URL and network; open the API health endpoint; use **Try again** if shown. |
| No search results | Clear a filter or choose another service/area; only active, configured providers appear. |
| Booking time rejected | Pick a future time with no conflicting request; check whether the provider requires a published slot. |
| Cannot edit a field | Some fields, including verification, are staff controlled; edit only your own account/profile. |
| Quote cannot be accepted | Refresh to view the current quote revision; the professional may have changed terms or service availability. |
| Image rejected | Use a supported image within the upload size limit; retry on a stable network. |
| Notification/push missing | In-app notifications work in the app; device push also requires permission, Firebase setup and a running worker. |
| Payment still pending | Browser return does not itself confirm payment; wait for server validation or contact staff in the configured environment. |

## 8. Privacy and safe use

Use a strong unique password. Booking addresses and conversations are private to the participants, but do not include unnecessary sensitive details. Only share payment information through the configured payment provider. Public profiles and reviews may be visible to other users. Report suspicious content to staff.
