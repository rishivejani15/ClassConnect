<p align="center">
  <img src="https://github.com/rishivejani15/ClassConnect/blob/main/demo/assets/icons/logo.png" alt="ClassConnect Logo" width="120" />
</p>

<h1 align="center">ClassConnect</h1>
<p align="center"><strong>Beyond grades. Towards mastery.</strong></p>
<p align="center">An Adaptive Mastery &amp; Engagement Platform (AMEP) connecting project-based learning, AI-assisted assessment, and educational insights in one unified ecosystem.</p>

<p align="center">
  <a href="https://class-connect-web.vercel.app/"><img src="https://img.shields.io/badge/Live_Demo-Try_ClassConnect-6366f1?style=for-the-badge" alt="Live Demo" /></a>
  <a href="https://github.com/rishivejani15/ClassConnect/stargazers"><img src="https://img.shields.io/github/stars/rishivejani15/ClassConnect?style=for-the-badge&color=yellow" alt="GitHub Stars" /></a>
  <a href="https://github.com/rishivejani15/ClassConnect/commits/main"><img src="https://img.shields.io/github/last-commit/rishivejani15/ClassConnect?style=for-the-badge" alt="Last Commit" /></a>
  <a href="https://github.com/rishivejani15/ClassConnect/releases"><img src="https://img.shields.io/github/v/release/rishivejani15/ClassConnect?style=for-the-badge" alt="Release" /></a>
</p>
<p align="center">
  <a href="#quick-start">Quick Start</a> • <a href="#features">Features</a> • <a href="#product-promo">Product Promo</a> • <a href="#architecture">Architecture</a> • <a href="#technology-stack">Tech Stack</a> • <a href="#build--release">Build &amp; Release</a> • <a href="#contributing">Contributing</a>
</p>
<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/React-20232A?style=flat-square&logo=react" alt="React" />
  <img src="https://img.shields.io/badge/TypeScript-3178C6?style=flat-square&logo=typescript&logoColor=white" alt="TypeScript" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Supabase-3FCF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase" />
</p>

---

## Why ClassConnect?

Grades tell us how a student performed. They don't always tell us what a student understands, where they struggle, or what they should learn next.

Teachers juggle projects, assessments, attendance and progress across fragmented tools. Students need structured guidance, parents need meaningful visibility, and institutions need actionable insights.

**ClassConnect** brings these workflows together through structured project-based learning (PBL), AI-assisted evaluation, and role-specific dashboards. Its goal is to support personalized, mastery-driven education while reducing manual work for educators.

---

## Product Promo

<p align="center">
  <a href="https://www.youtube.com/watch?v=zOAixLHb2so">
    <img src="https://img.youtube.com/vi/zOAixLHb2so/hqdefault.jpg" alt="ClassConnect Product Promo" width="640" />
  </a>
</p>
<p align="center">
  <a href="https://www.youtube.com/watch?v=zOAixLHb2so"><strong>▶ Watch the product demo on YouTube</strong></a> •
  <a href="https://class-connect-web.vercel.app/">Explore ClassConnect</a>
</p>

---

## Features

### For Students

- **Project-Based Learning:** Browse PBL collections, select mini-projects, and complete step-by-step tasks.
- **Multimedia Submissions:** Submit work through links, files and images.
- **Personal Progress:** Monitor project completion and learning progress.
- **AI-Assisted Quizzes:** Receive feedback on quiz responses.
- **Learning Assistant:** Ask questions and explore explanations with chatbot assistance.
- **Community Learning:** Participate in discussions and Q&A.

### For Teachers

- **Class Management:** Create classes, upload syllabi, and manage enrolled students.
- **AI-Assisted PBL Generation:** Generate project ideas and structured learning activities from syllabus content.
- **Mini-Project Workflows:** Define projects, steps, and submissions.
- **Real-Time Tracking:** Monitor completion, engagement and submission status.
- **Assessment Tools:** Generate quizzes and evaluate responses with AI assistance.
- **Workload Insights:** Review workload and productivity analytics.

### For Parents

- Review attendance analytics, assignment results and quiz performance.
- Follow academic progress and access class and teacher information.

### For Administrators

- **Institution Overview:** Monitor classes, teachers and students in one dashboard.
- **Learning Analytics:** Explore quiz trends and weak concepts.
- **Workload Analytics:** Understand teacher workload distribution.
- **Engagement Insights:** Review community participation and attendance patterns.

---

## Quick Start

### Live Demo

Explore the hosted web dashboard: **[class-connect-web.vercel.app](https://class-connect-web.vercel.app/)**.

### Prerequisites

- Flutter SDK with Dart 3.10.4 or later within the 3.x range.
- Node.js 22.12+ (or another supported Node.js version for Vite 7), and npm.
- A Firebase project and Firebase CLI.
- Android Studio or a supported Flutter development environment.
- API credentials for configured AI and storage services.

### Clone the Repository

```sh
git clone https://github.com/rishivejani15/ClassConnect.git
cd ClassConnect
```

### Run the Flutter Application

```sh
cd demo
flutter pub get
```

Create `demo/.env` with development credentials (see [Configuration](#configuration)). Configure Firebase for your target platform, then run:

```sh
flutter run
```

### Run the Web Dashboard

From the repository root:

```sh
cd dasboard-web
npm install
npm run dev
```

Configure Firebase in `src/firebase/firebase.ts`. The directory name `dasboard-web` follows the repository's existing spelling.

---

## Architecture

```mermaid
flowchart LR
    S[Students] --> M[Flutter App]
    T[Teachers] --> M
    P[Parents] --> M
    A[Administrators] --> W[React Web Dashboard]
    M --> F[Firebase Authentication]
    W --> F
    M --> D[(Cloud Firestore)]
    W --> D
    M --> FS[Firebase Storage]
    M --> AI[AI Services]
    M --> V[Supabase Video Hosting]
    W --> R[Analytics and Reports]
    D --> R
```

The mobile app supports learning workflows, while the React dashboard provides administrative analytics. Firebase connects authentication, persistent data and file storage; AI services support learning and assessment activities.

---

## How It Works

### Student Journey

```mermaid
flowchart LR
    A[Login] --> B[Browse PBL] --> C[Select Mini-Project] --> D[Complete Steps] --> E[Submit Work] --> F[Track Progress]
```

### Teacher Journey

```mermaid
flowchart TD
    A[Create Class] --> B[Upload Syllabus] --> C[Generate PBL] --> D[Define Mini-Projects] --> E[Assign to Students] --> F[Track Engagement] --> G[Evaluate Submissions]
```

---

## Technology Stack

| Layer | Technologies |
| --- | --- |
| Mobile Application | Flutter, Dart, Material 3 |
| Web Dashboard | React 19, TypeScript, Vite 7 |
| Web UI | Material UI 7, Emotion |
| Routing | React Router 7 |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| File Storage | Firebase Storage |
| Video Hosting | Supabase |
| AI Services | Groq; Google Generative AI (as described in project documentation) |
| Analytics & Charts | Recharts, fl_chart |
| Media & Documents | image_picker, file_picker, video_player, PDF tools |
| Notifications | Flutter notification services |

---

## Project Structure

```text
ClassConnect/
├── demo/                       # Flutter application
│   ├── lib/
│   │   ├── screens/            # Role-specific screens
│   │   ├── services/           # Firebase, AI and application logic
│   │   ├── theme/              # Material 3 styling
│   │   └── widgets/            # Reusable UI components
│   └── pubspec.yaml
└── dasboard-web/               # React administration dashboard
    ├── src/
    │   ├── pages/              # Role-specific dashboards
    │   ├── components/         # Charts, tables and UI components
    │   ├── services/           # Analytics and data services
    │   └── theme/              # Material UI styling
    └── package.json
```

---

## Configuration

### Flutter Environment

Create `demo/.env`:

```env
GROQ_API_KEY=your_groq_api_key_here
GROQ_CHAT_API_KEY=your_groq_chat_key_here
SUPABASE_URL=your_supabase_url
SUPABASE_KEY=your_supabase_public_key
```

Use development credentials only. An `.env` bundled as a Flutter asset is not a secret store. In production, proxy privileged AI requests through a trusted backend and never distribute service-role or private API keys in client builds.

### Firebase Configuration

Set up Firebase Authentication, Cloud Firestore and Storage. Configure each Flutter target and update `dasboard-web/src/firebase/firebase.ts` with your project's Firebase client configuration. Enforce authorization through security rules and trusted server-side checks.

---

## Analytics & Insights

| Metric | Description |
| --- | --- |
| Overview | Total classes, students and teachers |
| Enrollment | Class size distribution |
| Quiz Performance | Class-wise scores and trends |
| Weak Concepts | Concept-level learning gaps |
| Teacher Workload | Task distribution and workload insights |
| Community Engagement | Discussion activity and participation |
| Attendance | Daily and weekly attendance patterns |

---

## Running Tests

### Flutter

```sh
cd demo
flutter analyze
flutter test
flutter test --coverage
```

### Web Dashboard

From the repository root:

```sh
cd dasboard-web
npm run lint
npm run build
```

---

## Build & Release

See [GitHub Releases](https://github.com/rishivejani15/ClassConnect/releases) for any published application builds.

### Flutter Application

From `demo/`, after configuring target-specific dependencies and credentials:

```sh
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# Windows (on a configured Windows development machine)
flutter build windows --release

# iOS (on macOS with Xcode and signing configured)
flutter build ios --release

# Web (requires compatible plugins)
flutter build web --release
```

Verify target compatibility and successful release builds before distributing binaries. For Windows, package the complete release output directory, not just the executable.

### React Dashboard

From `dasboard-web/`:

```sh
npm run build
npm run preview
```

The production web build is generated in `dist/`.

---

## Privacy & Responsible AI

Review deployed Firestore and Storage security rules before using real student records. AI-generated projects, quizzes, feedback and evaluations should be reviewed by educators. Do not treat AI-generated scores as the sole basis for high-stakes academic decisions.

---

## Roadmap

- [ ] Advanced engagement index
- [ ] Enhanced mastery and competency scoring
- [ ] Expanded parent portal and notifications
- [ ] Offline progress synchronization
- [ ] Predictive learning analytics
- [ ] Multi-language support

---

## Contributing

Ideas, bug reports and improvements are welcome. Open an [issue](https://github.com/rishivejani15/ClassConnect/issues) to discuss changes, or fork the repository and submit a pull request.

---

## Team

**ClassConnect Team** — an initiative focused on adaptive learning, mastery and engagement.

See the [project contributors](https://github.com/rishivejani15/ClassConnect/graphs/contributors).

---

<p align="center"><strong>ClassConnect — Beyond grades. Towards mastery.</strong></p>
