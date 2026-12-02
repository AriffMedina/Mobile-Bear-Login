# 🦎 Herpetarium — Reptile keeper app

A **Flutter** app for keeping track of pet reptiles: species, age, weight, temperature and
humidity ranges, photos, and when each animal is **due to eat**. Authentication runs on
**Firebase Auth**, data comes from a **Spring Boot + PostgreSQL** API, photos live in
**Supabase Storage**, and an **AI assistant** (Gemini) answers questions about the collection.

| Repository | Link |
|---|---|
| Mobile app (this repo) | https://github.com/AriffMedina/Mobile-Bear-Login |
| Spring Boot backend | https://github.com/AriffMedina/herpetario-backend |
| Milestone 1 write-up | [`docs/hito-1` branch](https://github.com/AriffMedina/Mobile-Bear-Login/tree/docs/hito-1) |

> Theme change from *market* to *herpetarium* was approved in writing by the professor.

## Features

### Milestone 1 — Secure identity
- **OWASP login:** only empty-field checks and one generic message for any failure
  (no account enumeration). The Rive snake reacts: covers its eyes on the password,
  peeks when it is shown, gets angry on bad credentials and celebrates on success.
- **Sign-up** with a mandatory `@tecdesoftware.edu.mx` email, live password rules
  (8+ chars, upper, lower, number, symbol) and confirmation.
- **Password reset** dialog (`sendPasswordResetEmail`) with a neutral confirmation.
- **Sign-out** from the catalog app bar and from Settings.

### Milestone 2 — Final delivery
| Rubric item | Where |
|---|---|
| Supabase Storage + `imageUrl` | Pick a photo in the add/edit form → uploaded to the public `reptiles` bucket → URL saved in `imageUrl` (`lib/services/photo_storage.dart`, `supabase/storage.sql`) |
| Full CRUD with Spring Boot | Add (＋), edit, **feed today** and delete with confirmation (`lib/widgets/reptile_actions.dart`, `lib/screens/reptile_form_screen.dart`) |
| Catalog redesign + friendly network error | Photo cards with feeding status; "Server unavailable" view with **Retry** |
| Search / filters | Search by name or species, species filter, "Due to eat" filter |
| Profile badge in Settings | Avatar, name, email, sign-in method, member since, last sign-in, UID (copyable), sign-out |
| Google sign-in | "Continue with Google" on the login (popup on web, system browser on Android) |

### Extra points
| Extra | Implementation |
|---|---|
| AI assistant (+6) | `POST /assistant/chat` on the backend calls Gemini with the collection as context; the key never ships in the app |
| Voice search (+3) | Mic button in the search field (`speech_to_text`) |
| Animations (+2) | Custom **Rive** snake on the login + **LottieFiles** animations for loading, empty and error states |

## Running it

1. **Backend** (`herpetario-backend`): copy `application-dev.properties.example` to
   `application-dev.properties` and fill in the database and `gemini.api-key`.
   Run `src/main/resources/db/herpetario.sql` on PostgreSQL, then `./gradlew bootRun` (port `8090`).
2. **Supabase:** run `supabase/storage.sql` once on your project, then copy
   `lib/supabase_config.example.dart` to `lib/supabase_config.dart` with your project URL and anon key.
3. **Firebase:** enable *Email/Password* and *Google* sign-in. Web uses `lib/firebase_options.dart`;
   Android needs `android/app/google-services.json` and the debug SHA-1 registered.
4. Point the app at the backend: `flutter run --dart-define=API_URL=http://<your-pc-ip>:8090`
   (Android emulator: `http://10.0.2.2:8090`; web defaults to `localhost`).

All key files (`firebase_options.dart`, `google-services.json`, `supabase_config.dart`,
`application-dev.properties`) are gitignored.

## Tests

`flutter test` runs 40 tests: model rules (feeding countdown, age, payloads), validators,
photo MIME handling, the profile badge, the assistant chat, owner actions, catalog filtering
and a regression test for the catalog redraw.

## Credits

Sample reptile photos: Wikimedia Commons, see [`docs/photo-credits.md`](docs/photo-credits.md).
Lottie animations: LottieFiles (Lottie Simple License) by TheSub, iKAR, SM Rony and Tarryn Myburgh.
