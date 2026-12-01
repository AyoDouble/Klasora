# Klasora

<img src="public/klasora-logo.png" alt="Klasora — Your clique, your circle, your campus" width="320">

> **Your clique. Your circle. Your campus.**

Klasora is a real-time student social and study app built for university students. Chat with friends, organize private course spaces, track assignments, focus with Pomodoro, and get AI-powered study help in one place.

---

## Features

### Chats
- Private one-to-one conversations and group chats called Cliques
- Public clique discovery and direct joining, plus private-clique invite links and admin-approved join requests
- Clique member lists and admin-managed pinned messages
- Real-time messages, typing indicators, and sent/delivered/read receipts
- Search messages across conversations you can access
- Emoji reactions and message deletion
- Image and file attachments, plus recorded voice notes
- Peer-to-peer voice and video calls
- 24-hour Status updates

### Campus feed
- Shared text posts with replies and reactions, persisted in Supabase and delivered to connected users in real time
- Photo posts are not supported yet; older browser-only posts are not automatically published

### Courses and study tools
- Private course spaces with invitations for existing Klasora users
- Course chat, notes, file folders, and private file storage
- Homework tracker with subject, due date, priority, and notes
- AI homework breakdowns with concise action steps
- Pomodoro Focus timer with 25/5/15-minute modes and session statistics
- First-visit walkthrough and persistent bottom navigation for Chats, Courses, Focus, and Settings

### Klasora AI
- Groq-powered study assistant, including course-note-aware questions
- Generates flashcards and multiple-choice quizzes from saved course notes
- Interactive quizzes with answer feedback and scoring
- Uploaded PDFs are securely stored, but their contents are not yet extracted for AI summaries or study materials

### Account and preferences
- Email/password registration and sign-in, email verification, and password reset
- Optional Google sign-in when configured in Supabase
- Profile name and bio editing
- Dark and light themes, notification preference controls, and sign-out
- Responsive mobile and desktop layouts

## Tech Stack

| Layer | Technology |
|---|---|
| **Backend** | Node.js + Express.js |
| **Real-time** | Supabase Realtime |
| **Database** | Supabase (PostgreSQL) |
| **Auth** | Supabase Auth + application JWT |
| **File Uploads** | Multer + private Supabase Storage |
| **Voice/Video Calls** | WebRTC (peer-to-peer) |
| **Push Notifications** | Web Push (VAPID) |
| **AI Assistant** | Groq API |
| **Frontend** | Vanilla HTML, CSS, JavaScript |
| **Hosting** | Vercel (API and frontend) |

---

## Getting started

### Prerequisites
- [Node.js](https://nodejs.org) v22 or higher (required for the Supabase Realtime WebSocket transport)
- A [Supabase](https://supabase.com) account with a new project
- A [Vercel](https://vercel.com) account (for deployment)

### 1. Clone the repo
```bash
git clone https://github.com/YOUR_USERNAME/meno-app.git
cd meno-app
```

### 2. Install dependencies
```bash
npm install
```

### 3. Create your Supabase database
1. Create a new Supabase project.
2. In the Supabase Dashboard, open **SQL Editor → New query** and run the complete `supabase/schema.sql` file from this repository.
3. Copy your project URL and anon/service keys from the Supabase dashboard.

The schema creates private `course-files`, `chat-files`, and `profile-images` Supabase Storage buckets (object storage). Uploads go through the authenticated server, which checks actual file content, sets MIME metadata from that inspection, and enforces 25 MB course-file, 10 MB chat-attachment, and 400 KB profile-image limits. Profile images are decoded and re-encoded as WebP. Stored object keys are random and do not contain the original filename; display names remain in the app's metadata. Temporary signed URLs are used to display private profile images only to the signed-in user and their conversation participants.
For an existing project, rerun the complete `supabase/schema.sql` after pulling updates to create newly added tables, including shared community posts, replies, and reactions. A Supabase-GitHub integration does not apply SQL automatically unless database migrations are configured. If campus posts report that feed storage is missing, use the Supabase project connected to the backend, open **Dashboard → SQL Editor → New query**, run the latest complete `supabase/schema.sql` from GitHub, and select **Try again** in Klasora. Existing cliques default to private so they are not exposed by public discovery. Clique creators are the admins for approvals and pins; the server also checks clique membership before allowing room access and message actions.
4. In Supabase **Authentication → URL Configuration**, set the Site URL to your
   production URL, `https://klasora.vercel.app`. Add `https://klasora.vercel.app/**`
   and `http://localhost:3000/**` to Redirect URLs. For Vercel previews, add an exact
   preview URL or a team-scoped pattern such as
   `https://*-YOUR_TEAM_SLUG.vercel.app/**`; avoid a wildcard covering every Vercel
   project. Keep the local URL only for local development.
5. To enable Google sign-in:
   - In Google Cloud Console, create an OAuth Web application.
   - Add `https://klasora.vercel.app` under Authorized JavaScript origins, and
     `http://localhost:3000` only for local development.
   - Add `https://YOUR_PROJECT_REF.supabase.co/auth/v1/callback` under Authorized redirect URIs.
   - In Supabase **Authentication → Providers → Google**, enable Google and paste the
     Google client ID and client secret.
   - Restart Klasora and use **Continue with Google**. Supabase returns the provider session
     to the trusted app origin, where Klasora exchanges it for its protected application session.
6. For registration verification and password reset emails, configure Supabase
   **Authentication → SMTP Settings** for production. Keep the default Supabase email
   service for local testing only, then verify the email templates use Supabase's
   confirmation URL (for example `{{ .ConfirmationURL }}`) rather than a hard-coded
   localhost URL, and test both flows from the login screen.

### 4. Set up environment variables
On Windows PowerShell, copy the template with:
```powershell
Copy-Item .env.example .env
```
On macOS or Linux, use `cp .env.example .env`.

Open `.env` and set credentials from your Supabase project's
**Project Settings → API Keys**. Keep the secret key private and never commit `.env`.
Generate a new JWT secret locally with Node.js:
```powershell
node -p "require('node:crypto').randomBytes(48).toString('base64url')"
```
Copy the printed value into `JWT_SECRET` in `.env`. Generate your own value; it must
contain at least 32 characters. The placeholder in `.env.example` is not a usable secret.

The application requires `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and
`SUPABASE_SECRET_KEY` for sign-in and database-backed features. Replace all three
Supabase placeholders before starting the app; the secret key must remain server-side.

The following variables are required:
```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SECRET_KEY=your_supabase_secret_key
SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
APP_URL=http://localhost:3000
JWT_SECRET=replace_with_your_generated_secret
PORT=3000
```

Optional integrations such as Groq AI and push notifications are listed in `.env.example`.
Push notifications need a matching `VAPID_PUBLIC_KEY` and `VAPID_PRIVATE_KEY` pair.
To generate one with the installed `web-push` dependency, run this command in the project
directory and copy its output directly into your local `.env`:
```powershell
node -e "console.log(JSON.stringify(require('web-push').generateVAPIDKeys()))"
```
Keep the private key secret; do not paste it into chat or commit it. If you do not need
push notifications locally, leave both VAPID key values empty. Do not leave placeholder
or partial values: the server validates a provided pair when it starts.

### 5. Run locally
```bash
npm run dev
```

Open your browser and go to **http://localhost:3000**.

## Deploy to Vercel

1. Import the GitHub repository into Vercel. Keep the repository root as the **Root
   Directory** and use the repository's `vercel.json`; the build script bundles the
   Supabase browser client and the Express API is deployed as a Vercel Function.
2. In Vercel **Settings → Environment Variables**, set `SUPABASE_URL`,
   `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`, and `JWT_SECRET` for Production.
   `JWT_SECRET` must be a private random value of at least 32 characters. Keep the
   secret key server-only; never expose it through a `NEXT_PUBLIC_` variable or
   frontend configuration. Add `APP_URL=https://klasora.vercel.app` (or your custom
   domain) for auth redirects. Do not set `PORT`.
3. If this Supabase project already backs the current production app, its database and
   files stay in place; no database or object-storage transfer is needed. Apply any
   outstanding changes from `supabase/schema.sql` in the Supabase Dashboard's **SQL
   Editor**. The schema includes the private Realtime authorization policies required
   for room membership and community events. In **Realtime → Settings**, disable
   **Allow public access** so those private-channel policies are enforced. Do not reset
   the project or replace its existing data.
4. In Supabase **Authentication → URL Configuration**, set the Site URL to your Vercel
   production origin and add it to Redirect URLs (for example
   `https://klasora.vercel.app/**`). Add local and preview origins only when needed.
   Ensure confirmation and password-reset email templates use
   `{{ .ConfirmationURL }}`.
5. Add `GROQ_API_KEY` only if AI features are enabled. Push notifications are optional;
   configure a matching `VAPID_PUBLIC_KEY` and `VAPID_PRIVATE_KEY` pair, plus optional
   `VAPID_EMAIL`, if they are enabled. Redeploy after changing environment variables.

The same-origin Vercel API handles database-backed requests; Supabase Realtime carries
chat, presence, typing, and WebRTC call signaling. Vercel does not need a separate
Socket.IO host. Verify registration/login, chat history and delivery, room membership,
calls, feed events, uploads, and notifications on the deployed site before retiring the
old Railway service. Keep Railway available as a rollback option until those checks
pass; retiring the service itself is a manual dashboard action and is not performed by
this code change.

## Project structure

```
meno-app/
├── server.js          ← Node.js backend (API)
├── api/index.js       ← Vercel Function entry point
├── vercel.json        ← Vercel routing and build configuration
├── package.json       ← Dependencies
├── .env.example       ← Environment variables template
├── supabase/
│   └── schema.sql     ← Supabase database and Realtime policies
├── supabase-realtime.js ← Server-side Realtime publisher
├── scripts/
│   └── build-browser.js
├── .gitignore
└── public/
    ├── index.html     ← Full frontend (HTML + CSS + JS)
    └── sw.js          ← Service worker for push notifications
```

Course spaces are private by default. A course owner creates the space and can invite
existing Klasora users by email from the course management flow.

## Environment variables

| Variable | Required | Description |
|---|---|---|
| `SUPABASE_URL` | Yes | Supabase project URL |
| `SUPABASE_SECRET_KEY` | Yes | Server-only secret key for database access |
| `SUPABASE_PUBLISHABLE_KEY` | Yes | Public key for browser/client access |
| `APP_URL` | Production | Public application URL used for verification, OAuth, and password reset links; local default is `http://localhost:3000` |
| `PUBLIC_APP_URL` | No | Optional explicitly trusted public origin; takes precedence over `APP_URL` |
| `SITE_URL`, `SUPABASE_SITE_URL` | No | Optional public-origin fallback values |
| `JWT_SECRET` | Yes | Private cryptographically random secret, at least 32 characters |
| `PORT` | No | Server port (default: 3000) |
| `GROQ_API_KEY` | No | Groq API key for AI assistant |
| `GROQ_MODEL` | No | Optional Groq model name |
| `VAPID_PUBLIC_KEY` | No | For push notifications |
| `VAPID_PRIVATE_KEY` | No | For push notifications |
| `VAPID_EMAIL` | No | For push notifications |

## Responsive design
Klasora works on all screen sizes:
- **Mobile**: Bottom navigation, full-screen chat, and slide-in sidebar
- **Tablet / Desktop**: Full sidebar layout with chat panel

## Campus workspace
The responsive campus workspace adds a community feed, clique overview and study-room preview, study capsule and focus challenge, weekly timetable, academic profile, and assignment detail screens. Existing sign-in, password recovery, chat, course, assignment, and focus-stat APIs remain in use.

Timetable entries and the study-room timer are local browser experiences. Community posts, comments, and reactions use the configured Supabase backend; academic profile fields are stored on the signed-in user's account; private profile pictures are stored in the `profile-images` bucket. Academic details are available only through the authenticated self-profile endpoint. Conversation participant responses expose only identity fields and a temporary signed image URL, never the storage path or academic/account details. The profile marks academic details as self-reported because Klasora does not currently verify enrollment or awards. Its course-space count comes from the signed-in user's course memberships, recent-post activity is limited to the latest 100 campus-feed posts, and focus-session totals use the existing authenticated stats endpoint; streaks, mentors, and followers are not tracked.

The academic profile's university autocomplete uses a static snapshot of the National Universities Commission (NUC) [federal](https://www.nuc.edu.ng/nigerian-univerisities/federal-univeristies/), [state](https://www.nuc.edu.ng/nigerian-univerisities/state-univerisity/), and [private](https://www.nuc.edu.ng/nigerian-univerisities/private-univeristies/) university listings, retrieved on 2026-11-26. Type an institution name if it is not in the snapshot. The NUC directory does not provide a per-university faculty, department, or programme catalog, so those dependent fields are entered by the student, enabled in university-to-faculty-to-department order, and cleared when their parent selection changes. Use **Save academic details** to approve and persist the profile changes. The `users.faculty` and `users.department` fields are included in `supabase/schema.sql`; rerun that schema in Supabase when deploying this change.

Assignments, clique creation, completed focus sessions, and community feed actions use the existing authenticated APIs. Live study presence is not currently synchronized.

## Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## License

This project is licensed under the MIT License.

---
