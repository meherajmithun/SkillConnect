**SkillConnect — Feature improvement roadmap**

Prepared: 17 November 2026. Based on the current Flutter app, marketplace API, and implemented proposal requirements.

The next product milestone should make it easier for customers to return to a trusted professional, change an appointment, and understand what happens next. Start with **saved professionals and repeat booking**, **appointment rescheduling**, and **a booking timeline with reminders**. Together, these extend the existing customer/provider journey into a coherent next release.

The recommendations below are proposed product changes. They have not been implemented. Priority reflects the current codebase and expected user benefit; refine it with customer and professional feedback. Effort is relative rather than a delivery-date commitment.

The app already supports discovery and filters, comparison, maps, business profiles, portfolios, quotations, bookings, published slots, private messages, reviews, notifications, reports, promotions, staff verification, and basic analytics. The roadmap extends these existing capabilities.

| Order | Feature | Main users | Benefit | Priority | Effort |
| --- | --- | --- | --- | --- | --- |
| 1 | Saved professionals and repeat booking | Customers | Return to a trusted provider without repeating discovery. | High | Small–medium |
| 2 | Appointment rescheduling | Both roles | Agree on another time while preserving the booking. | High | Medium |
| 3 | Booking timeline and reminders | Both roles | Understand progress, next actions, and upcoming appointments. | High | Medium |
| 4 | Service menu with prices and duration | Both roles | Understand the offered work before requesting it. | High | Medium |
| 5 | Conversation inbox and photo attachments | Both roles | Find conversations and explain work with images. | Medium | Medium–large |
| 6 | Saved addresses and current-location search | Customers | Reduce typing and improve nearby discovery. | Medium | Medium |
| 7 | Completion confirmation and issue resolution | Both roles and staff | Handle unfinished or unsatisfactory work clearly. | Medium | Large |
| 8 | Verification application tracking | Professionals and staff | Understand verification requirements and decisions. | Medium | Medium–large |

1. **Saved professionals and repeat booking**

   Current behavior: customers can search, compare, and open professional profiles. There is no persistent shortlist or dedicated repeat-booking action.

   Add a save button to discovery cards and profiles, plus a Saved professionals screen. Add “Book again” to completed bookings. Reuse the provider, service, and area when still available; ask the customer to confirm the address, work details, and a fresh appointment time.

   Example: Nadia saves an electrician, returns a week later, opens Saved professionals, and requests another appointment.

   Completion criteria: saves persist across sign-ins/devices; saving twice creates one entry; customers can remove a saved provider; unavailable providers have a clear state; repeat booking checks current offerings and availability and creates a new request only after confirmation.

   Likely touchpoints: discovery/profile cards, a Saved screen, completed booking cards, and a customer-owned saved-provider relation.

2. **Appointment rescheduling**

   Current behavior: customers choose a time when requesting a booking. Actions allow acceptance, rejection, completion, and cancellation; there is no rescheduling workflow.

   Allow either participant to propose a new time for an accepted, upcoming booking. Show original and proposed times together, with accept, decline, and withdraw actions. Keep the original appointment until the other participant accepts. Start with one active proposal per booking and an explicit expiry. Pending requests can use cancel-and-request-again until that separate behavior is designed.

   Example: a professional cannot attend at 10:00, proposes 14:00, and the customer accepts the change without losing their conversation or agreed price.

   Completion criteria: only participants can propose/respond; accepting rechecks slot availability and prevents overlapping reservations; declining or expiry preserves the original appointment; acceptance moves the reservation atomically; completed/cancelled bookings cannot be rescheduled; both participants receive an update.

   Likely touchpoints: booking cards, appointment picker, calendar, notifications, and rescheduling proposal/history records.

3. **Booking timeline and appointment reminders**

   Current behavior: bookings show a current status and produce notification messages. There is no complete event timeline or appointment reminder workflow. Notifications already exist; the improvement is contextual progress and scheduled reminders.

   Show an ordered timeline: requested, accepted, rescheduled when applicable, and completed or cancelled. Display who must act next. Add a “Next appointment” card and reminder preferences, initially a day-before and one-hour-before reminder. Skip reminder times that have already passed when the booking is accepted.

   Notification taps should open the relevant booking, quotation, or conversation. Persist reminders in the inbox and use an enabled delivery channel for background alerts. Explain when background alerts are unavailable or permission is declined.

   Completion criteria: times follow the device's local time; rescheduling updates future reminders; cancellation stops future reminders; retries do not duplicate reminders; each role sees the correct next action; notification links respect ownership.

   Likely touchpoints: Activity, booking details, notifications, and calendar views. Use stable request references rather than parsing notification message text.

4. **Service menu with clear prices and duration**

   Current behavior: professionals select categories, set one starting price, and reply to custom quotations. Customers cannot browse a structured menu of individual services.

   Let professionals publish service cards containing a title, description, price type, price, estimated duration, and active state. Start with fixed-price and “from” pricing. Keep custom quotations for work needing assessment. Example: “AC inspection” or “Switchboard replacement labour.”

   Customers choose a service before an appointment. Explain inclusions/exclusions, including materials. Fixed-price services can prefill agreed scope and price; “from” pricing remains an estimate until confirmed.

   Completion criteria: the pricing basis is visible before submission; only the owner edits services; inactive services cannot receive new requests; booking terms survive later price changes; duration fits the selected slot; custom-quote bookings still work.

   Likely touchpoints: My business, professional profiles, booking/quote forms, and service-item records. Collecting service payment is a separate feature decision.

5. **Conversation inbox, followed by photo attachments**

   Current behavior: private text conversations and read receipts exist within bookings and quotations. Users enter through the related request.

   First add one inbox with recent conversations, counterpart name, request reference, last-message preview, unread count, and last activity. Open the existing conversation from this list. Keep messages tied to their booking or quotation.

   Then support photos for explaining a problem or sharing work progress. Provide preview, remove-before-send, loading/failure states, and retry. Evaluate documents, audio, and video later.

   Completion criteria: only the user's conversations appear; unread counts update after reading; old conversations retain request context; unrelated users cannot access messages or attachments; conversation images are private rather than exposed through public portfolio URLs.

   Likely touchpoints: Messages, Activity/navigation, conversation-list responses, and attachment metadata. The inbox can initially use the current refresh approach; instant delivery is a later enhancement.

6. **Saved addresses and current-location search**

   Current behavior: customers type an address for each booking. Discovery supports coordinate distance, but the Flutter app uses the selected area's center; business coordinates are entered manually.

   Add a private address book with Home/Office labels, address text, an optional map pin, and a default address. Allow selection and editing while booking. Add an optional “Use my location” action for nearby discovery, retaining manual area selection when permission is declined.

   Check provider service coverage separately from proximity: a nearby professional may not serve the requested area. Label distance as approximate straight-line distance until route distance is implemented.

   Completion criteria: customers manage only their own addresses; booked addresses remain historical snapshots after address-book edits; precise addresses are visible only to relevant participants and authorized staff; declined location permission leaves discovery usable; unsupported service areas receive a clear explanation.

   Likely touchpoints: Account, discovery filters, booking forms, map picker, and saved-address records.

7. **Completion confirmation and booking issue resolution**

   Current behavior: a professional can mark an accepted booking completed. General reports exist, but there is no booking-linked completion acknowledgment or resolution case.

   Add a completion-request step. After the professional marks work done, the customer confirms completion or reports an issue linked to the booking. Staff review the agreed scope, timeline, relevant conversation, and submitted evidence. Define which staff roles can access that evidence.

   Specify an acknowledgment window and escalation behavior before release. Preserve already-completed bookings. Keep complaints separate from public reviews and define when review eligibility begins.

   Completion criteria: participants see the request and outcome; duplicate active cases are prevented; customers track case status and resolution notes; unrelated accounts cannot access cases; staff decisions have an author and timestamp.

   Likely touchpoints: booking lifecycle, reports, review eligibility, notifications, and staff case management. Refunds require a separate service-payment model because existing checkout pays for promotions.

8. **Verification application and progress tracking**

   Current behavior: staff can verify/unverify professionals and customers see a badge. There is no structured application or applicant progress view.

   Add a checklist, submission form, application state, and reasoned staff decision. Start with profile completeness and relevant qualification information. Decide the minimum evidence needed before collecting sensitive identity documents.

   Show Not submitted, Under review, Approved, or Changes requested. Explain the badge to customers, allow resubmission, and preserve existing verified profiles during rollout.

   Completion criteria: applicants see requirements and feedback; only authorized staff approve; evidence stays private; decisions have a history; incomplete applications cannot be submitted; the public badge matches the decision.

   Likely touchpoints: My business, profiles, staff verification queue, and application records.

**Suggested release sequence.** Validate each milestone as a complete customer/provider journey.

| Milestone | Included features | Demonstration of completion |
| --- | --- | --- |
| Next release: easier repeat bookings | Saved professionals, Book again, rescheduling, timeline and reminders | A customer returns to a saved provider, requests a job, agrees to a new time, and sees the updated appointment and next action. |
| Following release: clearer  requests | Service menu, inbox, photo attachments, saved addresses | A customer chooses a service and address, shares a problem photo, and finds the conversation again. |
| Trust release | Completion confirmation, booking-linked issues, verification applications | Both parties confirm the outcome or track a resolution; professionals follow verification progress. |

**Later candidates.** Evaluate Bangla/English language selection, recurring booking requests, provider replies to reviews, calendar export, and provider insights showing requests, acceptance/completion rates, and quote conversion over time. Revenue reporting needs a reliable agreed-price/payment basis. Service payments, refunds, and escrow need a separate product specification. Validate demand before adding each feature.

**Validation approach.** Use a customer account, a professional account, and staff where needed. Cover successful actions, decline/cancellation, unavailable services/slots, repeated submission, and unauthorized access. Test on a narrow phone screen and under weak-network conditions. Observe whether users can complete the task without explanation before expanding scope.

**Recommended first task.** Implement saved professionals and Book again. This is bounded and reuses existing discovery, profiles, and booking forms. Follow with rescheduling and contextual booking updates to complete the next milestone.

Evidence for existing features: [API contract](API.md), [proposal coverage](PROPOSAL_COVERAGE.md), [marketplace routes](../backend/src/marketplace.js), [discovery/profile screens](../mobile/lib/screens/discover.dart), [booking/quote screens](../mobile/lib/screens/activity.dart), [messages](../mobile/lib/screens/messages.dart), [professional dashboard](../mobile/lib/screens/professional.dart), and [staff routes](../backend/src/admin.js).
