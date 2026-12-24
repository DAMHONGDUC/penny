# Penny – Implementation plan

Review of the "Penny – Sổ chi tiêu" spec (2026-12-09). The project folder is empty, so this plan starts from scratch.

**Verdict:** the spec is workable, but a few parts will cause bugs: the Face ID challenge is not tied to Firestore rules, `ensureMonth()` breaks offline, receipt matching uses the wrong time window, and transactions have no transaction date (`occurredAt`). Fix these before writing code, then reorder the weeks so the app is usable early.

**Decided:**

- Keep the server-side Face ID challenge (Cloud Functions) for cloud mode, designed in §2.1.
- Add a **local-only mode**: no account, no data synced to the cloud. The user picks the mode at first launch and can migrate later. Designed in §2.3.

---

## 1. Spec issues and proposals

### 1.1 Must fix (bugs / security holes)

| # | Spec item | Problem | Proposal |
|---|---|---|---|
| 1 | Face ID: Cloud Functions `issueChallenge` / `verifySignature` | Firestore rules only see the Firebase ID token, not the verify result → if verify just returns `ok`, the server **adds no protection**. The challenge needs network → app cannot open offline. | `verifySignature` returns a **custom token** carrying `deviceId` + `unlockedAt` claims; rules require these claims for all data. Offline → unlock with an on-device signature check, cache read-only. See §2.1. |
| 2 | `ensureMonth()` | `runTransaction` **fails offline**; two devices initializing the same month overwrite each other. | `WriteBatch` + `set(merge)` with **fixed doc IDs** (month `catId` = template `catId`) → running it any number of times gives the same result. |
| 3 | Transactions only have `createdAt` | Manual entries for past dates get `createdAt` = save time → stats land in the **wrong month**. | Add `occurredAt` (transaction date). `monthKey` is derived from `occurredAt`; receipt matching uses it too. |
| 4 | Receipt matching: "`createdAt` within the last 15 minutes" | Measured from **share time**, so a receipt shared 20 minutes later misses. | ±15 minutes around the **time printed on the receipt** (OCR). No time read → same `amount`, pending within 24h, ask the user. |
| 5 | `txId` dedupe | A "does this txId exist" query is not atomic and does not work offline. | Collection `receipts/{bankKey_txId}` with the transaction code as doc ID → a duplicate write overwrites the same doc. |
| 6 | Account deletion from the client | The client cannot recursively delete subcollections. Apple revoke needs a **fresh** `authorizationCode`. | Cloud Function `deleteUserData` (Firestore `recursiveDelete` + delete `users/{uid}/` in Storage). Apple: re-sign in with Apple → `revokeTokenWithAuthorizationCode()` → delete user. |

### 1.2 Should change (less work / less review risk)

| # | Spec item | Problem | Proposal |
|---|---|---|---|
| 7 | Local data encryption with AES wrapped by ECIES | The Firestore offline cache cannot take custom encryption; the app sandbox already has iOS Data Protection. | **Drop.** |
| 8 | Scan screenshots on return to the app | Needs **full read** access to Photos (the opt-in "Penny" album in §2.6 asks for it separately); with "Limited Access" new screenshots are invisible; draws App Review questions. | Move to **v1.1** as an opt-in setting. MVP: Share Extension + manual confirm. |
| 9 | Payee name (EMVCo tag 59) | Personal-account QRs often **lack** tag 59, or carry the account holder's name; non-EMVCo codes carry nothing. | No name → "Không rõ người nhận"; the user names a fixed bill once. Category memory is keyed `merchants/{bin_account}` for bank transfer codes, else `qr_<FNV-1a hash>` of the merchant account templates (or the raw text). No code is refused. |
| 10 | Bank app links | No bank publishes a link of its own that carries the transfer (checked 2026-12-22: public app-link files, and Zalo's APK, which gets its bank links from its server). MoMo's app is the exception: `momo://?action=shareExtension&code=<QR content>` (read from its Android app 5.19.0, undocumented, not confirmed on iOS) opens its QR payment with the code, so Penny uses it (`BankApp.codeLink`) and skips the sheet. Vietcombank 6.6.3 and VietinBank 6.1.2 ship encrypted code (DexProtector), which Penny does not break; their manifests show only schemes that open the app. A third-party page such as `dl.vietqr.io` stays ruled out. | Open the picked wallet's app by its own URL scheme (`vietcombankmobile://`, `vietinbankipay://`, `momo://`, declared in `LSApplicationQueriesSchemes` and Android `<queries>`), never a web page in between; the amount goes to the clipboard and the QR, with its amount, to Photos. A sheet (`BankHandoffSheet`) says how to pick that picture before the bank opens. |
| 11 | Wallets are v1.1, but the QR confirm screen already has "Choose wallet" | Contradiction. | MVP: seed 4 wallets (Cash, VCB, VietinBank, MoMo), **no balance**. v1.1 adds `balance`, updated with `FieldValue.increment` in the same batch as the transaction. |
| 12 | Statistics | Firestore aggregation queries (`sum`) need network. | Load the month's transactions (`monthKey ==`) and compute on the client — a month is a few hundred docs. |
| 13 | Per-user daily Gemini quota | Firebase AI Logic only has a **per-minute** per-user rate limit. | MVP: `firebase_ai` + App Check (limited-use tokens) + per-minute rate limit + GCP budget alert. Daily quota ships with the Pro tier (v1.1) via a Cloud Function. |
| 14 | Linking Google + Apple | Apple "Hide My Email" → different email → `account-exists-with-different-credential`. | Link only from Settings while signed in (`linkWithCredential`); handle that error explicitly and guide the user. |
| 15 | "This month and later months" | Future months may already be initialized (transactions entered for future dates). | Write the template + update every initialized `months/{m}` with `m ≥ current month`. |

---

## 2. Architecture

```text
Flutter UI (features/*/presentation)
   │ Riverpod providers
   ▼
Controllers / use cases (features/*/application)
   │
   ▼
Repository interfaces (features/*/domain)
   │  picked once at startup from StorageMode
   ├── cloud: Firestore (offline) / Storage
   └── local: drift (SQLite) / app documents folder
   │
   ├──▶ firebase_ai (quick note, category, bill scan; off in Settings, §2.11)
   ├──▶ MethodChannel ──▶ Swift: SecureEnclavePlugin (cloud mode)
   └──▶ App Group ◀── PennyShare (Share Extension)

Cloud Functions (cloud mode only): issueChallenge · verifySignature · deleteUserData (MVP) · geminiQuota (v1.1)
```

### 2.1 Device key with a server challenge

**Face ID is asked only when the user turned the app lock on in Settings (off by default).** The device key itself never prompts: it is tied to the phone, not to a face or a fingerprint. With the lock on, `LockController.confirmIfEnabled` asks before the key signs.

The server only opens data to a session signed by the Secure Enclave key of a device still listed in `devices`. After signing, the server exchanges the signature for a **custom token**. Firestore rules check the claims in that token.

```text
App                      Cloud Functions                 Firestore
 │ (0) Google/Apple sign-in, first time: createKey ─▶ devices/{deviceId}.publicKey
 │──(1) issueChallenge(deviceId)──▶│──(2) challenges/{id} {uid,deviceId,exp 60s}──▶
 │◀──────(3) {challengeId, nonce}──│
 │ (4) lock on? Face ID → SE signs nonce
 │──(5) verifySignature(id, sig)──▶│ (6) read + mark used (transaction), verify
 │◀──(7) custom token {deviceId, unlockedAt}
 │ (8) signInWithCustomToken ─────────────────────────▶ rules read claims
```

| Step | Who | Detail |
|---|---|---|
| 0 | `SecureEnclavePlugin.createKey` | EC P-256, `kSecAttrTokenIDSecureEnclave`, `.privateKeyUsage`, no biometric flag. Public key exported as X9.63 (65 bytes) → server converts to SPKI/JWK to verify. Rules allow creating `devices/{deviceId}` when signed in with `google.com` / `apple.com`. |
| 1–3 | `issueChallenge` (callable, App Check enforced) | Checks `devices/{deviceId}` exists. 32-byte random nonce. `challenges/` is top-level; rules **deny clients** read/write. |
| 4 | `SecureEnclavePlugin.sign` | `ecdsaSignatureMessageX962SHA256` → DER signature. Key gone, or only one from build 28 and earlier (tied to Face ID, never used again) → distinct error → re-sign in with Google/Apple → `deleteKey` + `createKey`. |
| 5–6 | `verifySignature` | In a transaction: challenge matches `uid` + `deviceId`, not `used`, not expired → mark `used`. `crypto.verify('sha256', nonce, publicKey, sig)`. |
| 7 | `verifySignature` | `createCustomToken(uid, {deviceId, unlockedAt})`. Needs the **Service Account Token Creator** IAM role on the Functions service account. |
| 8 | Firestore rules | Every path under `users/{uid}` (except `devices`) requires `request.auth.token.deviceId != null` and `unlockedAt` within the last **30 days**. |

| Situation | Handling |
|---|---|
| Sign-in | Steps 0–8 once, right after Google / Apple sign-in |
| Sync with claims under 29 days old | No Face ID: the sync runs on the existing token |
| Sync with older claims | App lock off: steps 1–8 run without asking, then it syncs. App lock on: automatic sync skips and the card says Face ID is needed; **Sync now** asks, then runs steps 1–8 |
| Device key gone (reinstall, or a key from build 28 and earlier) | The device signs out; the next sign-in registers a new key |
| Offline | Nothing to do: the app reads and writes the device database; the sync waits for the network |
| Sign out another device | Delete `devices/{deviceId}` → that device cannot get new challenges; its old token dies within 30 days (or `revokeRefreshTokens(uid)` to cut every device now) |
| Development on the simulator | No Secure Enclave => `devUnlock` returns a token without a signature, **only for the uids listed in Firestore `config/simulator`, field `uids` (array)**. Written by hand in the Firebase console; no document means nobody. The simulator's App Check debug token has to be registered too. A phone with a key always signs |

§2.1 only guards the cloud copy. The app lock is always `local_auth` (§2.3), signed in or not, and nothing is written to Firestore outside a sync, so no write can be refused later.

### 2.2 Folder layout

```text
penny/
  lib/
    app/            router (go_router), theme (tokens, motion.dart), bootstrap, flavor config
    core/           logger, errors, constants, firebase init, month_key, db/ (drift schema + migrations),
                    penny_text_thinking/ (money, days, words and the filter before AI, §2.11)
    features/
      sync/         offline-first sync with the account's cloud copy, server unlock (§2.1)
      auth/         Google + Apple, linking, account deletion
      lock/         `local_auth` app lock, lock screen
      categories/   templates, ensureMonth, category management
      wallets/      seeded wallets
      transactions/ CRUD, list, "Needs confirmation"
      qr_pay/       scanner, payment QR reader (any code), confirm screen, bank app links
      receipt/      Share Extension intake, OCR, transaction matching
      ai/           Gemini gateway, answer checks, on/off switch (§2.11)
      quick_note/   chat with review cards (§2.11)
      bill_scan/    bill photo → filled-in add screen (§2.11)
      bills/        bill photo storage, thumbnails, in-app viewer, "Penny" album (§2.6)
      stats/        overview, charts (donut / bars / by day / 6 months), comparison, filters
      saved_qr/     saved QR list, due-day reminders (§2.8)
      budget/       daily limit, threshold check after each save, local notifications
      settings/
  ios/
    Runner/SecureEnclavePlugin.swift
    PennyShare/     Share Extension (images + text)
  functions/        TypeScript: issueChallenge, verifySignature, deleteUserData, devUnlock (simulator, listed accounts)
  firebase/         firestore.rules, storage.rules, firestore.indexes.json
  docs/
```

Each feature exposes only its public surface (repository interface + providers); no feature imports another feature's `data/`. Every repository is a `Local…Repository` (drift); only `sync/` talks to Firestore.

### 2.3 Offline first, optional sync

**Decided:** the device database is the only source the app reads and writes. There is no first-launch storage choice; the welcome pages lead straight to Home. Signing in with Google or Apple (Apple on the iPhone only; Settings => Tài khoản => Đăng nhập, the `/sign-in` screen) is optional and only adds a cloud copy that syncs **every 6 hours** and when the user taps **Đồng bộ ngay**.

| Area | Signed out | Signed in |
|---|---|---|
| Source of truth | drift (SQLite) in the app's documents folder | Same; Firestore holds a copy |
| Bill photos (off for now, §2.6) | App documents folder | Same; the sync uploads missing ones to Storage `users/{uid}/bills/` and downloads ones this device lacks |
| App lock | `local_auth`, see below | Same |
| Copy off the device | None (no backup file since 2026-12-22); optional OS backup switch | The cloud copy |
| Delete | Delete all data on this device, the quick note chat included | Delete account removes the cloud copy and the quick note chat; the other device data stays |

**How a sync decides.** No per-record clocks: the cloud user document holds `syncRev`, bumped by every upload; the device keeps the revision it last saw (`sync_rev`) and a dirty flag (`sync_dirty`) set by any drift write except the sync's own (`LocalChanges`). A change made while a sync runs keeps the flag set for the next one, and turns a running download into a merge so it is not wiped.

| Cloud changed since last sync? | Device changed? | Action |
|---|---|---|
| Cloud empty | — | Upload |
| No | No | Nothing |
| No | Yes | Upload, deleting cloud documents the device no longer has |
| Yes | No | Download, replacing the device data |
| Yes | Yes | Merge: add the cloud records the device lacks, keep the device copy where both have one, then upload |

A merge never loses a record, but a record deleted on one device while the other also changed may come back. A first sign-in on a phone that already has records is a merge, so nothing on either side is lost. Signing out forgets the revision and the device key; the data stays on the device.

**When it runs.** On launch, every 15 minutes while the app is open, and when it comes back to the front — each time only if 6 hours have passed. iOS gives no guaranteed background run, so a phone that is never opened does not sync. Sample data never syncs.

**Biometric lock.** `local_auth` (Face ID / BiometricPrompt) gates the UI on launch and on resume after 5 minutes, when the user turns it on. The database key is **not** bound to biometrics: re-enrolling Face ID or a fingerprint invalidates such a key, and that would destroy the user's data. The database file relies on the OS encryption (iOS Data Protection, Android file-based encryption), as in §1.2 #7.

**Bill scan.** A photo goes to Gemini unless the user switched it off in Settings; then the phone reads the bill alone. Built as in §2.11.

**Export.** The encrypted `.penny` backup and its restore were removed on 2026-12-22: Penny is local first, and a user who wants a copy off the phone signs in and syncs.

| Action | How |
|---|---|
| Data export | For reading elsewhere, not for restoring. **CSV** (one row per transaction: date, type, amount, category, payment source, merchant, note; UTF-8 with BOM so Excel shows Vietnamese) or **PDF** (one page per month: totals, category chart, transaction list). Range: this month / 3 months / a year / all. Not encrypted — the screen says so before the share sheet opens |

**Privacy.** The quick note chat is kept on the device and, signed in, synced like other data (§2.11), so the store privacy answers list it as user content. Signed out, nothing leaves the device except a sentence, title or bill photo sent to Gemini unless switched off in Settings (§2.11), the sound of a spoken quick note when the phone cannot recognise it by itself (Apple or Google), and the coordinates the system geocoder (Apple or Google) turns into a place name, on "Dùng vị trí hiện tại" and for each new transaction while the location permission is on. Turn off Analytics collection; Crashlytics is on by default and switched off in Settings => Dữ liệu => "Gửi báo lỗi". A report holds the error, its step and the steps before it, never the log data, amounts, notes or payees (`AppLogger`, `SDCrashText`). App Privacy labels and the Play Data safety form describe the whole app, so they list what the sync stores, precise location included.

**Location (schema v27).** A transaction may carry a place ("Vị trí", on Add transaction and the detail screen). A transaction made today gets it by itself (`PlaceTagger`): the add screen reads the position once as it opens and shows it, every other way to record reads it right after the save, which never waits for it nor fails with it. Not for another day's transaction, nor one recorded from a notification. The permission is asked once per launch as the tabs first show (`LocationAsk`), while the system still can; refusing it is the way to switch this off. The sheet also takes a typed name, or reads the position again on its button; nothing is read in the background. The name stays editable; clearing it drops the coordinates. The `penny/location` channel uses CoreLocation on iOS and `LocationManager` on Android, with no SDK added, and the position is never logged. Not in the CSV or PDF export.

### 2.4 Daily budget and alerts

One spending limit per day. The user picks an amount (quick picks 200k / 300k / 500k / 1tr) and can leave some categories out (rent, bills), since fixed costs would break the limit on day one.

| Item | Decision |
|---|---|
| What counts | Expenses with `occurredAt` today (device time zone), status `paid` or `pending` — a pending QR payment is money the user meant to spend; it stops counting when they answer "Not this one" |
| Thresholds | 50%, 80% and 100%, each switchable (50% since schema v24). A save that passes several at once raises only the highest. Each fires **at most once per day**: the day key + threshold is stored (`budget_alerts` table / shared preferences) |
| When it is checked | Right after a transaction is saved, edited or confirmed, on the device that did it. A past-date entry never alerts |
| How it is sent | **Local notification** (`flutter_local_notifications`) — no server, so it works in local-only mode and offline |
| Permission | Asked when the user first turns the budget on (iOS prompt, Android 13+ `POST_NOTIFICATIONS`), never at launch. Denied → the Home row still shows the state |
| Lock screen | "Hide amounts" on by default: "Over today's budget — open Penny for details". Off: "Spent 540,000 đ, 40,000 đ over" |
| Actions | Android: "See details" and "Mute today"; iOS: the same as notification actions |
| Home | "Today 420,000 / 500,000" row with a progress ring, opens the budget screen |
| Cloud mode, two devices | MVP: only the device that saved alerts. v1.1: a Firestore-triggered function sends FCM to the user's other devices |

Data: cloud `users/{uid}/settings/budget` {`dailyAmount`, `excludedCategoryIds`, `alertAt50`, `alertAt80`, `alertOver`, `hideAmounts`}; local, the same fields in a `settings` table.

### 2.5 Statistics chart types

The Statistics screen has a chart picker; the choice is saved per device (shared preferences).

| Type | Shows |
|---|---|
| Donut (default) | Share by category; tap a category to show its amount in the centre |
| Bars | One horizontal bar per category, longest first |
| By day | One column per day of the month, the highest day highlighted |
| 6 months | Monthly totals as a line with the 6-month average dashed |

All four come from the same month query (§1.2 #12), plus one query for the last 6 months' totals, so the picker adds no data work.

### 2.6 Bill photos: in-app viewer and "Penny" album

**Off for now (2026-12-22, owner's call).** The code stays; `billPhotosProvider` (`lib/features/bills/providers.dart`) hides it.

| What | While off |
|---|---|
| Screens | No Bills screen entry, photo card, Bill camera mode, card / paper receipt method or album switch |
| Photos already saved | Stay on the phone, not shown |
| "Khớp bằng biên lai" | Still confirms a pending payment; the picture is not kept |
| Sync and Storage | No photo is uploaded or downloaded; no Storage bucket is needed |

To turn it back on: create the bucket, set `billPhotosProvider` and `billPhotosInCloud` (`firebase/functions/src/index.ts`) to true, put `"storage": {"rules": "storage.rules"}` back in `firebase/firebase.json`, then deploy. The onboarding and permission texts no longer mention bill photos.

Every bill photo the app receives — taken in bill scan (week 10) or shared in from a bank app or Photos (Share Extension / Android share intent) — is kept with its transaction, can be viewed again inside Penny, and can also be saved to a **"Penny" album** in the phone's photo library.

```text
Camera / share ──(1) image──▶ Penny ──(2) compress 1600px + thumb 320px──▶ app documents/bills/{txId}.jpg
                                 │                                        (cloud mode: also Storage users/{uid}/bills/)
                                 ├──(3) link──▶ transaction.billPhoto {path, thumbPath, sha256, source}
                                 └──(4) if album on──▶ Photos / MediaStore album "Penny"
```

| Step | Decision |
|---|---|
| 1 | Sources: bill scan camera, bill scan "pick from library", shared receipt images. QR images saved for the bank app (week 6) are **not** bills and stay out of the album |
| 2 | Two files per bill: 1600px JPEG (q 80) to read small print, 320px thumbnail for lists. Gemini still gets its own ~1024px copy (week 10) |
| 3 | The transaction keeps `billPhoto`. Cloud mode uploads to Storage and **keeps the local copy** so the viewer works offline; a second device downloads on first view and caches it |
| 4 | Album, opt-in: asked once after the first bill is saved, then a setting. `sha256` is stored so the same image is never added twice |

**In-app viewer.**

| Where | What |
|---|---|
| Transactions tab → "Bills" segment | Grid of thumbnails grouped by month, merchant and amount under each, filter by wallet / category |
| Transaction detail | Bill thumbnail; tap → full screen with pinch zoom (`InteractiveViewer`), share, "Open in Photos" when it is in the album, replace, delete |
| Bill scan review | The photo stays visible at the top while the user checks the lines AI read |

**The "Penny" album per platform.**

| | iOS | Android |
|---|---|---|
| API | `PHAssetCollectionChangeRequest` (create "Penny" once, keep its `localIdentifier`) + `PHAssetCreationRequest`, creation date = bill time | `MediaStore` with `RELATIVE_PATH = Pictures/Penny` (Android 10+); Google Photos and the gallery show it as an album |
| Permission | Creating and filling an album needs **`.readWrite`** access, not add-only — this reverses "no full Photos access in MVP" (§1.2 #8), but only when the user turns the album on. Limited access: verify in the week 1 spike whether the album can be created; if not, fall back to add-only (photo goes to Recents, no album) and say so | None on Android 10+; `WRITE_EXTERNAL_STORAGE` with `maxSdkVersion 28` below |
| Package | `photo_manager` (album + date), or a small Swift / Kotlin method channel if it cannot set the date | same |

**Local-only mode.** Photos in the album are part of the photo library, so **iCloud Photos / Google Photos may upload them** — outside Penny's control. The prompt and the setting say this in local mode, and the album stays off by default there; the in-app copy never leaves the device.

**Delete.** Deleting a transaction deletes Penny's copies; the album copy belongs to the user's library and stays (the dialog says so). "Delete all data on this device" / account deletion likewise leave the album alone.

### 2.7 Motion

Motion explains where things go and confirms that money was recorded; it never decorates. Rules:

1. **Short and calm**: 150–400 ms, ease-out on enter, ease-in on exit. Nothing flashes, pulses, shimmers or loops — a loading state is a still skeleton plus text, not a shimmer.
2. **One owner**: durations and curves live in `app/theme/motion.dart` (`Motion.fast` 150 ms, `Motion.base` 250 ms, `Motion.slow` 400 ms; `Easing.emphasizedDecelerate` / `emphasizedAccelerate` from Material 3). No literal `Duration(...)` in feature code.
3. **Reduce Motion respected**: when `MediaQuery.disableAnimationsOf(context)` is true (iOS Reduce Motion, Android "Remove animations"), every transition becomes a 150 ms cross-fade or nothing, and numbers appear at their final value.
4. **Platform navigation stays native**: go_router uses the platform's page transition — Cupertino slide on iOS with the swipe back from anywhere on a pushed page (`SwipeBackPageTransitionsBuilder`; a switch, slider or chip row under the finger keeps its own drag), predictive back (`PredictiveBackPageTransitionsBuilder`) on Android 14+.
5. **Haptics carry the important moments**, matched to the platform: selection tick on picks, a light impact on save, an error pattern on a failed unlock. Off when the system turns haptics off.

| # | Moment | Animation | Time | Flutter |
|---|---|---|---|---|
| 1 | Unlock succeeds | Face ID icon settles, lock screen fades through to Home | 300 ms | `FadeThroughTransition` (`animations`) |
| 2 | Unlock fails | Icon shakes sideways 3 times, 6 px, + error haptic | 300 ms | `TweenAnimationBuilder` offset |
| 3 | Home opens | Balance counts up from the last value seen (not from 0); progress bar and budget ring grow to their value | 400 ms | `TweenAnimationBuilder<int>` + tabular figures so digits do not jump |
| 4 | Budget crosses 80% / 100% | Ring colour blends from orange to red; no pulse | 250 ms | `AnimatedContainer` / `ColorTween` |
| 5 | + button → Add transaction | Button grows into the full screen | 350 ms | `OpenContainer` (container transform) |
| 6 | Chi / Thu switch | Selected pill slides, amount colour cross-fades | 200 ms | `AnimatedAlign` + `AnimatedDefaultTextStyle` |
| 7 | Category picked | Circle fills orange and settles from 0.92 to 1.0 scale, selection haptic | 200 ms | `AnimatedScale` + `AnimatedContainer` |
| 8 | **Save** (the peak moment) | Button turns into a check, light haptic, screen closes, the new row slides into the list and its highlight fades out | 250 ms + 400 ms | `AnimatedSwitcher`, `SliverAnimatedList.insertItem` |
| 9 | QR found | Viewfinder corners close onto the code, haptic, confirm screen slides in | 200 ms + platform push | `AnimatedPositioned` |
| 10 | Receipt matched → "Paid" | Card collapses, the list closes the gap | 250 ms | `SizeTransition` + `SliverAnimatedList.removeItem` |
| 11 | AI reads a bill | Still skeleton; status text steps "Reading…" → "Sorting into categories…"; rows appear one after another, 40 ms apart, 400 ms in all | ≤ 400 ms | `AnimatedSwitcher` for text, staggered `FadeTransition` |
| 12 | Chart type change | Old chart fades out, new one fades in | 250 ms | `FadeThroughTransition` |
| 13 | Chart first shown | Donut sweeps clockwise; bars grow; line draws left to right | 400 ms | `fl_chart` built-in `duration` / `curve` |
| 14 | Donut legend tap | Segment moves 4 px outward, centre text cross-fades | 200 ms | `fl_chart` `radius` + `AnimatedSwitcher` |
| 15 | Month change | Content slides in the swipe direction | 300 ms | `SharedAxisTransition` (horizontal) |
| 16 | Swipe to delete | Row slides out, "Deleted · Undo" snackbar for 4 s | platform | `Dismissible` + `SnackBar` |
| 17 | Light ⇄ dark | Colours blend | 200 ms | `AnimatedTheme` (MaterialApp default) |
| 18 | Storage mode / export format pick | Border and radio dot animate | 200 ms | `AnimatedContainer` |
| 19 | `.penny` export | Determinate progress while encrypting, then the share sheet | — | `LinearProgressIndicator(value:)` |

Not used: Lottie or other full-screen animations, confetti, parallax, looping shimmer — they add weight and break rule 1. The peak moment (8) is the only one with a second beat.

**Performance.** Test in profile mode on a low-end Android phone (the slowest one available) and an older iPhone: no dropped frames on 3, 5, 8 and 13. Wrap the charts and the list in `RepaintBoundary`; never animate `Opacity` on a large subtree — use `FadeTransition`.

---


### 2.8 Recurring income and expenses ("Thu chi cố định")

Bills paid to the same QR every month — rent, electricity, water, internet, school fees — are a feature of their own: saved once, with a deadline and reminders, then paid from a list instead of scanned again. Money that comes in on a schedule — a salary, rent received — is kept the same way, as a fixed income.

**Kind.** Each item is an expense or an income (`kind`, schema v10; older rows and cloud documents read as `expense`). Its category is of the same kind. An income has no QR code, its source row reads "Nhận vào", its amount shows green (a fixed expense stays yellow), and its reminders carry no Trả ngay / Đã trả buttons. The scan screen lists only fixed expenses.

**List** ("Thu chi cố định", the home quick action "Cố Định"): a Chi | Thu toggle on top shows one kind at a time; the add button adds that kind. Each row shows the name, its source, where it stands (paid, due, overdue) with its due date, and the amount. A tap opens the detail.

**Detail** (`/fixed-bill-detail`): edited in place and saved at once, the reminders planned again. Cards: the name and an optional description (schema v13), each typed in place behind a pencil, with this period's status; this period's amount, behind a pencil too; the details — category, source, amount mode, repeat, due, reminders. The category is picked in the transaction screens' category sheet (picking the other kind moves the item to it); every other row opens its editor (chips, segments, day strip, wheel) right under it. No payee card: the code stays on the item for the scan screen's pay flow. One bottom action, "Đã chi" or "Đã thu", records the transaction now (title = name, description = description) and closes the next unpaid period (`payBillNow`); there is no bank app button. The delete link sits under the cards. Reminder taps open the detail. The full form (`/fixed-bill`) is only for adding one.

**One way in: the "Thêm hoá đơn cố định" screen.** A QR becomes a fixed bill only on that screen; nothing is saved silently. Three doors open it:

| Door | Opens with |
|---|---|
| "+ Thêm" above the list on the QR scan screen | Camera |
| Settings → Hoá đơn cố định → "+ Thêm" | Camera |
| "Hoá đơn cố định" switch on the QR confirm screen, turned on | QR, recipient and amount already filled; back to the confirm screen after "Lưu" |

**Editing** (screen 19) opens from: the "Sửa" button beside the confirm screen's fixed bill switch when paying a fixed bill, a long press on a row in the scan screen's list, and Settings → Hoá đơn cố định. Turning the confirm screen's switch off asks before deleting the fixed bill; the switch is hidden for a dynamic one-time QR.

**Paying** (the confirm screen for a fixed bill): the QR is optional; category and wallet are chips on the screen, never a sheet; the amount is this period's and always editable (a `fixed` bill keeps its own amount, a `last` bill remembers the new one). Two bottom actions: "Đã trả" records the payment as paid now and closes the bill's next unpaid period with no bank app, and "Lưu & mở {bank}" saves it pending and opens the bank app as before. With no bank behind the wallet, "Đã trả" is the only action.

**Sources** (Settings → Nguồn tiền): six are seeded, in this first order: Tiền mặt (a stack-of-notes mark), Vietcombank, VietinBank, MoMo, then the credit lines VietinBank Credit and MoMo Ví Trả Sau, each with its bank's mark and a card badge, owing nothing (an existing install gets the missing ones after its sources). Schema v15 drops the other banks earlier versions seeded, unless a transaction or fixed bill uses one; that one stays as the user's own. Lists and the source sheet switch between two tabs: Tài khoản (cash, the e-wallets with any ordinary source the user adds, and the banks, each part split by a full-width line) and Tín dụng (the credit lines); a source moves only within its part. Holding a source and dragging it sets the order every source list and chip row follows. Every reorderable list works that way (`AppReorderList`, `AppReorderGrid`: sources, fixed items, categories): no edit button or edit mode; holding an item gives a firm haptic and makes it grow, and the others slide as it is dragged.

**Credit cards** (Settings → Nguồn tiền): the user adds sources; a credit card keeps its debt. Owed = `creditOwed` as last set + paid transactions on the card since `creditOwedAt` (income on it is a refund). "Cập nhật số dư" sets the figure and restarts the count; paying the card off is not recorded in Penny, so the user updates the figure after paying. Penny has no card payment category (schema v20 turned earlier card payments into expenses in Khác and removed the money they had put on the card).


```text
"+ Thêm" ──▶ Thêm hoá đơn cố định ──(1) QR: Quét / Từ ảnh ──▶ read the payment QR (static only)
                                   ├─(2) name, category, wallet, amount mode
                                   ├─(3) deadline + reminders
                                   └─(4) "Lưu" ──▶ saved_qrs ──▶ ReminderScheduler

Home "Quét QR" ──▶ QR scan ──(5) tap a fixed bill ──▶ QR confirm (prefilled) ──▶ pending + bank app
```

| Step | Decision |
|---|---|
| 1 | The screen opens on the camera; "Từ ảnh" decodes a QR image the landlord or utility sent (`google_mlkit_barcode_scanning`, system picker, no full Photos access). A dynamic one-time QR (tag 54 amount + tag 62 reference) is refused with the reason |
| 2 | Name is suggested from the account name (tag 59); category suggested from `merchants/{bin_account}` |
| 3 | Defaults: monthly, due day empty (no reminders until set), reminders 1 day before + due day at 09:00 |
| 4 | "Lưu" is enabled once there is a QR and a name; nothing is written before |
| 5 | The scan screen lists fixed bills under the viewfinder, sorted by **due soon**, then most used. Tap → the confirm screen filled in, with the switch on and Sửa beside it; the transaction links `savedQrId` |

**What is stored.** The raw EMVCo payload (so the same QR image can be shown again to the bank app, rendered with `qr_flutter`), parsed bank BIN + account + account name, and the user's own fields:

| Field | Meaning |
|---|---|
| `name`, `icon` | "Tiền nhà", picked from the category icons |
| `amountMode` | `fixed` (rent: same every month, prefilled) · `last` (electricity: prefill last month's amount, user edits) · `ask` |
| `categoryId`, `walletId` | Defaults for the confirm screen |
| `repeat`, `dueDay`, `dueDate` | Deadline: monthly / quarterly by day (1–31, clamped to month end), or one date |
| `remindOffsets`, `remindAt`, `remindOverdue` | e.g. `[1, 0]` days before, `09:00`, `true` |
| `lastPaidMonth`, `useCount` | "Paid this month" tick and sorting |

A dynamic QR that already carries an amount (tag 54) and a one-time reference (tag 62) is for one payment: the switch is hidden for it, since paying it twice would fail or pay the wrong order.

**Changing the QR image.** The edit screen shows the QR itself (rendered from the stored payload with `qr_flutter`, tap → full screen at max brightness so it can be scanned from another phone) with two actions: **Quét lại** (camera) and **Từ ảnh** (system picker + ML Kit decode). Any code is accepted except a one-time one (amount + reference). Then:

| New QR vs old | What happens |
|---|---|
| Same payee (same merchant key) | Replaced silently; name, amount, deadline and reminders kept |
| Different payee (landlord changed bank) | Confirm sheet showing old → new account number (else payee name) before saving, since money will go elsewhere |
| Dynamic one-time QR | Refused with the reason; the old QR stays |

Past transactions keep the account they were paid to; only later payments use the new QR.

**Deadline and reminders.** Each saved QR can carry a deadline, set on the add screen and changed on its edit screen:

| Setting | Values |
|---|---|
| Repeat | Monthly · Quarterly · Once (a date) · None |
| Due | Day 1–31; a day past the month's end means the last day |
| Remind | Any of 3 days before · 1 day before · on the due day (default: 1 day before + due day) |
| Time | Default 09:00 |
| Overdue | On by default: every morning until marked paid, at most 7 days |

```text
save / pay / edit QR ──(1)──▶ ReminderScheduler ──(2) next 2 alerts per QR──▶ flutter_local_notifications
app opens, timezone change ──(1)──▶            └─(3) skip if lastPaidMonth = this period
notification tap ──(4) "Trả ngay" → QR confirm, prefilled · "Đã trả" → records the payment, cancels the rest
```

1. Rescheduling runs after every change and on each app start, so alerts survive reboots, timezone changes and app updates (Android: `RECEIVE_BOOT_COMPLETED` is handled by the plugin).
2. Only the next 2 alerts per QR are scheduled: iOS keeps at most **64 pending** local notifications, and with ~10 saved QRs that leaves room for the §2.4 budget alerts.
3. A period counts as paid when a transaction with that `savedQrId` is confirmed paid in it, or the user taps "Đã trả".
4. "Đã trả" from the notification needs the amount: for `fixed` and `last` it uses the saved amount; for `ask` it opens the app instead. Android shows both actions; iOS shows them on long press.
5. Text follows the §2.4 "hide amounts" setting: "Tiền nhà đến hạn ngày mai" without the amount by default.
6. Permission is asked the first time a deadline is set, the same prompt as the budget (§2.4). Cloud mode with several devices: each device schedules its own; marking paid syncs, so the others drop theirs on next start (FCM push in v1.1).

**Data.** Cloud `users/{uid}/saved_qrs/{id}`; local, a `saved_qrs` table in drift. Included in the `.penny` backup and the migration; **not** in CSV/PDF export (an account number has no place in a spending report). The payload may hold a bank account number, not a secret, but the list sits behind the app lock like everything else. Schema v5 keeps only the payload and `payee_name` (was `account_name`); bank and account are read from the payload when it is a bank transfer code. Schema v6 adds two notification master switches, each saved on its own: `remind_on` per fixed bill (off silences that bill's reminders and keeps its days, time and overdue option) and `notify` on the daily budget settings (off sends no 80% / 100% notice and keeps both options). Each shows on its row as a bell badge on the leading icon. Notifications, camera and photos are asked for after onboarding; a permission refused before opens a guide sheet with an Open Settings button.

### 2.9 Notifications screen (inbox)

```text
budget / bill / savings services ──Notice──▶ InboxNotificationGateway ──▶ LocalNotificationGateway (OS)
                                                     └──▶ inbox_entries (drift, v12)
TransactionActions.add / confirmPending ──InboxNotes──▶ inbox_entries
inbox_entries ──▶ Home bell (unread badge) ──▶ /notifications ──tap──▶ mark read + NoticeRouter
```

1. Every notice the app raises, the daily spending reminders (§2.10) aside, is kept in `inbox_entries` (schema v12), **on the device only**: not synced, not in the backup.
2. A scheduled notice is stored when it is planned, with `fire_at` in the future, and is listed only once that time has passed. A replan or cancel drops the rows of that notice id that are not due yet; what already fired stays.
3. Transactions raise no OS notice, but they are kept in the inbox too: spent, received, waiting for confirmation, confirmed. Each one names its amount.
4. The OS text still follows "hide amounts" (§2.4, §2.8 point 5). The inbox always shows the amount: as the full budget text, or as a coloured amount on the row (out red, in green, fixed bill yellow).
5. Unread rows are tinted and dotted. A tap marks the row read and opens its payload through `NoticeRouter`: `bill` opens the fixed bill, `budget` the budget, `savings` the savings goal, `tx:<id>` the transaction, `pending` the confirm list. "Mark all read" sits at the bottom while anything is unread.
6. The Home bell shows the unread count ("9+" above 9). It refreshes when the app resumes, so a notice that fell due in the background is counted.

### 2.10 Daily spending reminders

Three local notifications a day remind the user to write down what they spent, around the times people shop and eat. Settings => Nhắc ghi chi tiêu (`/log-reminder`).

| Item | Decision |
|---|---|
| Times | Morning 08:30 · midday 12:30 · evening 19:00; each has its own time and switch, under one master switch |
| Default | On; the choice is per device (shared preferences) |
| Schedule | Each repeats daily by itself, so it takes one of iOS's 64 pending slots and keeps firing while the app stays closed. `ReminderPlanner` leaves 3 slots for them |
| Tap | Opens manual entry (payload `log`) |
| Inbox | Not listed and not counted by the bell: three lines a day would bury the rest |

### 2.11 Quick note, category prediction and bill reading

```text
quick note ──sentence──▶ SpendingText (phone) ──hard?──▶ Gemini ──▶ review cards ──Save──▶ transaction
bill photo ──▶ Gemini, else TextReader + BillParser (phone) ──▶ add screen, filled in ──Save──▶ transaction
title ──▶ CategoryAdvisor: history ▶ known words ▶ Gemini ▶ "Chưa rõ"
```

| Item | Decision |
|---|---|
| Entry | The bar's centre button opens `/quick-note`; the QR scan sits in Home's top row. The icon is a plain sparkle: Google wants its approval before a third party shows a product icon, and never one on its own |
| Quick note | One card per transaction read; nothing is saved without its Save. A sentence with no amount, even after Gemini, is answered "Chưa rõ" in words, with no card, button or sheet. A sentence that gives one transaction opens `NoteEditSheet` at once: amount, title, category and source, with Save, and "Thêm chi tiết" for the full add screen. Several stay as cards, and Edit opens the sheet for one. Closing the sheet keeps the changes on the card |
| Chat history | One continuous chat: each sentence and its cards are a row of `quick_note_messages` (schema v28), with day headings, newest at the bottom, 20 at a time and older ones loaded on the way up. A saved card comes back saved and an unsaved one can still be edited and saved; loading asks Gemini nothing and opens no sheet. "Xoá lịch sử" asks first and removes the messages, never a transaction. Signed in, the sync carries the chat in upload, download, merge and prune; with two phones both changed the merge rule stands, so a cleared message may come back. "Delete all data" and account deletion remove it. No message text is logged. Not included: separate conversations, search, export |
| Edit sheet | In the page's colour (`AppDraggableSheet`), so its cards stand out; other sheets keep theirs. It follows the finger: at the top it cross-fades into the add screen, with no second page sliding in and no blank frame (`ExpandedPage`), released sooner it settles back, dragged down it closes. Its fields scroll first and then move the sheet. The add screen gets the same amount, title, category, source and day, by drag or by "Thêm chi tiết"; a category the user picked is never replaced there, and one the card showed stands while the title does. Saving there marks the card; X or back leaves it unsaved |
| Cards and input | A card takes 85% of the chat's width on Penny's side. It is three lines: title with the Penny AI mark, and amount; category, day, time and source (the line may wrap); Sửa and Lưu in equal halves. The input box always has a border: neutral at rest, a softer accent when focused, the accent while listening. Voice starts and stops in one motion of the box, keyboard open or closed; a refused microphone leaves it as it was. With Reduce Motion nothing here animates |
| Voice | The microphone in the input box turns speech into text there (`VoiceInput`, `penny/voice`): Apple Speech on iOS, on the phone when the language allows it, and `SpeechRecognizer` on Android (microphone permission asked on the first tap). While it listens, `VoiceWave` in the box moves with how loud the voice is (`level`, 0 to 1); the X beside it stops and drops what was said. It stops after 2 seconds of silence. The user reads the text over and sends it; no sound is kept |
| Hard sentence | Several amounts, no category found, or no amount read while the sentence holds a digit or a number word (`mayHoldAmount`); "aaaa" is answered "Chưa rõ" on the phone. When only the category is missing, only the title is sent |
| Category order | The user's own titles of the last year (accents ignored, one title inside the other counts, half weight every 90 days, amount and hour settle a tie), then `VietnameseText.categoryWords`, then Gemini. A category the user picked is never replaced |
| Add screen | Gemini is asked 1 second after typing stops, once per title until the app closes |
| Bill | One bill is one transaction: total to pay, shop, main goods as the note, printed day and hour. What is not read stays empty; what the app filled is tagged "Gợi ý". The photo is never attached, and every temporary file is deleted |
| Reading on the phone | `core/penny_text_thinking/`, one way in: `SpendingText` (`entries`, `mayHoldAmount`, `printedDate`) and `TextFold`. Behind it `AmountReader` (figures), `NumberWords` ("năm mươi nghìn", "5 chục", "triệu rưỡi", slang "củ", "lít", "xị"), `NotMoney` (phones, codes, years, percentages, measures), `DayReader`, `ClockReader`, `DayPart`, `PrintedDate`. No network, no AI, no feature types; the words it knows are in `VietnameseText`. Bill and receipt layouts stay in their features and use it |
| Open source behind it | No package is added: none reads Vietnamese spending in Dart. The rules are rewritten in Dart after Duckling (BSD), chrono (MIT), NeMo text processing (Apache-2.0) and vietnormalizer (MIT); sample phrases are in `open_source_cases_test.dart`, licences in `assets/licenses/`, registered by `AppBootstrap.licenceAssets` |
| Left unread on purpose | Foreign money (no rate), "tuần trước" alone (no exact day), a bare "ba mươi" (no unit), sums over the 999.999.999 cap |
| Switches | `billScanProvider` (iOS and Android) shows Bill mode; `billPhotosProvider` stays off, so no photo storage, no Bills screen, no album |

**Gemini.** `firebase_ai`, Gemini Developer API, model `gemini-3.5-flash-lite`, structured JSON checked field by field in `AiAnswers`.

1. It runs on a second Firebase project with no billing, as its own `FirebaseApp` (`AiFirebase`, started on the first question). App Check (`AppCheck`): App Attest with DeviceCheck fallback on iOS, Play Integrity on Android, the debug provider in debug builds.
2. Its options come from the dart-defines `AI_SENDER_ID`, `AI_PROJECT_ID`, then `AI_API_KEY` and `AI_APP_ID` on iOS, `AI_ANDROID_API_KEY` and `AI_ANDROID_APP_ID` on Android. With one missing, everything is read on the phone and the setting is hidden.
3. Android asks Gemini as iOS does. Not proven yet: Play Integrity on an APK installed outside Google Play; a refusal falls back to the phone's own reading.
4. It gives up after 8 seconds (20 for a photo). One phone may ask 10 times a minute and 60 an hour (`AiBudget`, in memory). Going over that, a timeout, 429, refusal or bad answer falls back to the phone's own reading. The tag "Penny AI" takes the place of the chat's title while Gemini may be asked (keys set and not switched off), and marks each card Gemini helped with; it does not prove the last call went through.

**Privacy.** The app decides by itself when to ask Gemini: no consent sheet (owner's decision, 2026-12-23). It is on by default; Settings => Dữ liệu switches it off (`aiEnabledProvider`), and the info buttons there and in the chat say what is sent. Sent: the sentence or title, today's date, category names, and the bill photo at 1024 px with its location data removed. Never sent: saved transactions, balances, accounts. Neither the sentence nor the answer is logged; the sentence and its cards are kept in the chat history. The free tier lets Google use this content and lets people read it, and the info in Settings says so.

**Limits of the free tier** (Gemini API Additional Terms, read 2026-12-23): it may not serve users in the EEA, the UK or Switzerland, nor an app likely to be used by people under 18. Requests per minute and per day are shared by all users.

## 3. Firestore – changes from the spec

```text
challenges/{id}                 ← NEW, top-level, Admin SDK only: uid, deviceId, nonce, expiresAt, used
users/{uid}
  devices/{deviceId}            publicKey (X9.63), name, createdAt, lastUnlockAt
  category_templates/{catId}    as in spec; default set below
  months/{yyyy-MM}
    categories/{catId}          catId = template ID (fixed)
  wallets/{walletId}            name, sortOrder, kind (standard | credit), creditOwed, creditOwedAt   ← v8: the user adds sources; a credit card keeps its debt
  merchants/{bin_account}       name, lastCategoryId
  transactions/{id}
    amount (int, in đồng)
    occurredAt  ← NEW, monthKey derived from it
    createdAt, updatedAt, paidAt
    billPhoto   ← NEW: {storagePath, sha256, source: camera|share|library, inAlbum} (§2.6)
    placeName, latitude, longitude  ← v27: where it was made; coordinates only when read from the phone
    ...other fields as in spec
  receipts/{bankKey_txId}       ← NEW: transactionId, amount, occurredAt, source
  saved_qrs/{id}                ← NEW: kind (v10; missing = expense), name, description (v13), icon, payload, payeeName (older docs: accountName), amountMode, amount, categoryId, walletId, repeat, dueDay, dueDate, remindOffsets, remindAt, remindOverdue, lastPaidMonth, useCount (§2.8)
  quick_note_messages/{id}      ← NEW: message, sentAt, cards (JSON)
  settings/budget               ← NEW: dailyAmount, excludedCategoryIds, alertAt50, alertAt80, alertOver, hideAmounts (§2.4)
```

| Item | Content |
|---|---|
| Indexes | `transactions`: (`monthKey`, `occurredAt desc`); (`status`, `createdAt desc`) |
| Firestore rules | Own `users/{uid}` only; every path except `devices` requires the `deviceId` + `unlockedAt` ≤ 30 days claims (§2.1); `challenges/` denied to clients. Field checks: `amount` int > 0, `type` ∈ {expense, income}, `monthKey` matches `^\d{4}-\d{2}$` |
| Storage rules | `users/{uid}/**` only, same claims as Firestore, `image/*`, < 2 MB |

**Default categories** (seeded with fixed IDs, editable and hideable later). Expense, 15: Ăn uống `food` · Di chuyển `transport` · Mua sắm `shopping` · Nhà cửa `housing` · Hoá đơn `bills` · Du lịch `travel` · Giải trí `entertainment` · Hẹn hò `dating` · Học tập `education` · Hiếu hỉ `gifts` (weddings, funerals, presents) · Sức khoẻ `health` · Thể thao `sport` · Tiết kiệm `savings` · Đầu tư `invest` (stocks, gold; kept out of spending like Tiết kiệm, with its own monthly goal) · Khác `other`. Income, 5: Lương `salary` · Thưởng `bonus` · Bán đồ `selling` · Freelancer `freelance` · Khác `other_income`. The picker shows them 5 per row, 3 rows, the 14th tile being "+ Add", which opens category creation. The add screen's grid shows the first nine and a "Khác" tile that opens the rest in a sheet, Sức khoẻ among them. Schema v7 moves an existing device the same way: Travel takes Health's slot from the current month on, earlier months keep their list. Schema v10 adds Thể thao and Freelancer the same way, each before its kind's Khác. Nhà cửa, Hoá đơn and Tiết kiệm start excluded from the daily budget (§2.4). Schema v21 adds AI, Cà phê, Làm đẹp, Thú cưng and Con cái. Schema v25 widens the set to 69 expense and 27 income categories (`DefaultCategories.addedV25`), each before its kind's catch-all from the current month on; one whose name the user already made is left out, and rent, utilities, insurance, tax and loans start excluded from the daily budget. Add category also offers narrower suggestions (45 expense, 22 income) that never repeat a default; one the month already has, hidden or not, is left out.

One category moves money rather than spend it, so stats treat it apart:

| Category | Counted in "Đã chi" and the charts | Why |
|---|---|---|
| Tiết kiệm | No; its own "Để dành" line under the month total | Money set aside, not spent; counting it would make a saving month look expensive |

It still lowers "Còn lại tháng này", since the money has left the wallet.


**Two sections.** Each kind shows its categories under Chính and Phụ (`secondary`, schema v26) in Manage categories and in the full category lists. The everyday defaults, and any category the user makes, start in Chính; the wider set added in v25 starts in Phụ. A tile's actions move it to the other section, dragging sorts inside one section, and restoring defaults puts the default ones back in their section.

**Custom categories.** The Add category screen asks for name, icon and colour (picked together in a sheet, `CategoryLookSheet`, shared with Manage categories; 16 theme colours, or any ARGB colour by sliders or hex in `CategoryColorSheet`, stored in the same `tone` field as 0xAARRGGBB with at least 20% alpha), type (expense / income), whether it counts toward the daily budget, and a scope (§1.2 #15):

| Scope | Writes | Next month |
|---|---|---|
| **This month and later** (pre-selected) | `category_templates/{catId}` + this month + every month already initialized after it | Shown: `ensureMonth()` copies it |
| This month only | `months/{this month}/categories/{catId}` only | Not shown |

The new category is selected on return to the Add transaction screen. Its ID is generated once (`uuid`) and reused in every month, so stats can follow it across months. Hiding or deleting later asks the same scope question; a deleted category keeps its past transactions, shown under its old name. Nhà cửa and Hoá đơn start excluded from the daily budget (§2.4).

---

## 4. Roadmap: 3 phases (12 weeks, ~2–3h per evening)

Each phase ends with a build real users can install, so feedback arrives before the next phase starts. Local-only mode is in from phase 1: the drift layer is built alongside Firestore from week 4, and a phone-only user can back up before anything else ships.

| Phase | Weeks | Ships | Users can |
|---|---|---|---|
| **1 · Core ledger** | 1–5 | TestFlight (closed) | Lock the app, choose cloud or phone-only, record spending by hand, manage categories, see the month as a donut, back up |
| **2 · Pay by QR** | 6–9 | TestFlight (open) | Scan any payment QR and open the bank app, keep fixed bills with deadlines and reminders, confirm receipts, set a daily budget with alerts |
| **3 · Smart & release** | 10–12 | App Store 1.0 | Scan bills with AI, view bill photos and the "Penny" album, use all 4 charts, export CSV / PDF, move between cloud and phone-only |

Face ID stays in **week 3**: every data rule depends on its claims, so building it later means rewriting the rules and the sign-in flow. If a phase runs late, its last week's extras move to the next phase; the phase's build still ships.

### Status (2026-12-11)

Built on `feat/phase-1`, phone-only mode. Everything that needs Firebase, a real device or a third-party service waits for those.

| Area | Built | Waiting |
|---|---|---|
| Phase 2 · QR | Payment QR reader that refuses nothing (EMVCo fields from any network; bank and account from a NAPAS bank transfer code), confirm screen (payee card: the payee, or "unknown payee"; a bank transfer code adds bank, full account number, holder or "not in the code"; an amount from the code says so; the picked category keeps its icon and colour; the wallet sheet applies on tap and is never remembered), a Mock QR scan switch in Settings for debug builds (no camera, a sample code lands on the confirm screen), merchant category memory, a paid mark (verified icon) on paid expense rows, pending → Paid / Not this one, one-time codes refused, QR image saved to Photos (add-only, Swift channel) | Bank deeplink prefill checked on real bank apps |
| Phase 2 · Fixed bills | Add/edit, amount modes, monthly/quarterly/yearly, due-day clamp, reminders (60-alert cap), mark paid, notification actions Trả ngay / Đã trả (both open the app; `ask` bills open the QR confirm) | Action labels on iOS follow a language change only after the next launch |
| Phase 2 · Receipts | On-device OCR (Apple Vision on iOS, ML Kit on Android), parser for Vietcombank / Techcombank / MB text, matching (±15 min printed, else 24 h), `receipts` table dedupe (schema v3), "Khớp bằng biên lai" on Needs confirmation; Share Extension `PennyShare` (image or text → App Group `group.app.dd.penny` inbox, matched when Penny opens or resumes); Android share target `PennyShareActivity` with the same types, kept in the app cache | App Group enabled on the App ID for device builds, parsers checked on real receipts |
| Phase 2 · Budget | Daily amount, excluded categories, Home row, once-a-day alerts | — |
| Phase 3 · Stats | Donut, bars, by day, 6-month trend, kept per device; date filter (day / range / month / year) with comparison; chart motion §2.7 #12–15 (fade, span slide, donut sweep, legend lift) | — |
| Phase 3 · Search, categories | Accent-free search, detail screen, reorder, hide, restore, icon change; a colour picked apart from the icon (schema v4: `tone` on categories, `categoryTone` snapshot on transactions, cloud field `tone`; null follows the icon, restore defaults clears it) | — |
| Phase 3 · Bills, export | Photo on a transaction (1600 px + 320 px thumb), Bills grid, viewer, album copies once per picture (sha256 kept on the device); CSV (BOM, CRLF) and PDF with range and warning; "Penny" album switch (off by default, read-write, add-only fallback) | — |
| Extras | en/vi switch, sample-data switch (separate `penny_demo` database), launcher icon, 3 onboarding pages, OS backup switch (Documents excluded by default) | — |
| Sync §2.3 | Offline first: every repository is drift. Firebase starts only when `GoogleService-Info.plist` is bundled (`cloudReadyProvider`); Apple sign-in through `signInWithProvider`, Google through `google_sign_in` (a sheet instead of a Safari page; needs the `REVERSED_CLIENT_ID` URL scheme in Info.plist), from `SignInScreen`; `SyncController` syncs on launch, every 15 minutes while open and on resume once 6 hours have passed, and on **Đồng bộ ngay**; `SyncPlan` picks upload / download / merge from `syncRev` and the dirty flag; `DataCopier` copies, merges and prunes (batches of 400) | Sync is on only in a flavor whose `GoogleService-Info.plist` is in `env_assets/`: `make env-<flavor>` installs it and the Xcode phase "Firebase Config" bundles it. Android: `google-services.json` in the same folder; without it the two Google Gradle plugins are not applied and the build stays on the phone. A real sign-in on an Android phone |
| Account §2.3 | `SignInScreen` (`/sign-in`, opened from Settings => Tài khoản): Apple (iPhone only), Google, then the first sync; signed in, Settings => Tài khoản is one row opening `AccountScreen` (`/account`): sync status, sync now, sign out (key and sync state forgotten, data stays on the device and in the cloud), delete account from the bin (sign in again, Apple token revoked, `deleteUserData` removes `users/{uid}`, challenges and the Auth user; the device data stays) | — |
| Face ID §2.1 | Functions `issueChallenge` / `verifySignature` / `devUnlock` (TypeScript, `asia-southeast1`, App Check enforced, tested with `node:test`); device key channel (`createKey`, `sign`, `deleteKey`): Secure Enclave on iOS, Android Keystore (`PennyDeviceKeyChannel.kt`), neither asking for a face or fingerprint, the same key and signature formats, so the server is the same; `CloudUnlockGate` (in `sync/`): device registered at sign-in, server unlock → custom token only when the claims are missing or older than 29 days, simulator → `devUnlock`; App Check (debug provider in debug builds, App Attest with DeviceCheck fallback, or Play Integrity, in release); a lost key signs the device out | Deploy to `penny-dev` / `penny-prod`, Token Creator IAM role, App Check debug token, real-device test of the key (a build 28 key → "missing") |
| Payment methods | Settings => Hình thức thanh toán (Danh mục took its place in Home's quick access): Apple Pay, payment QR / transfer, card / paper receipt, cash, each with how to record it, a tag (ready to use / needs setup) and its button; Apple Pay needs a Shortcuts automation the user makes once (iOS lets no app create one): the guide opens a new one and lists the steps for iOS 17–26 or iOS 27 and later; the action it adds is Penny's own, "Ghi vào Penny" (`LogToPennyIntent`), which opens `penny://app/add?amount=&note=`, and turns ready the first time that link opens Penny (the guide's test run does not count) | Apple Pay automation checked on a real iPhone |
| Errors | `AppLogger.error` and the startup hooks report through the kit's `SDCrashReporter`; `CrashlyticsReporter` sends them unless the user switched it off. An error notice reports before it shows (`AppNoticePresenter`): the failure behind it goes as fatal, the only kind Crashlytics sends at once, so the console's crash-free rate counts it. Every screen, and the whole app, sits in an `AppErrorBoundary` (kit `SDErrorBoundary`): a screen that fails to build shows "Thử lại" and a way back, the rest of the app goes on | Crashlytics enabled in the Firebase console, a test report from a real iPhone |
| Notice sounds | Every top notice plays a short sound of its own for success, error or info (`AppSound`, called by `AppNoticePresenter`; WAV files in `assets/sounds/`, all made for Penny). Settings offers three light sets, Soft (the default), Drop and Chime, and Off; picking one plays it and is kept on this phone, not synced. `penny/sound` uses `AudioServices` on iOS and `SoundPool` on Android, no package added; silent mode keeps it quiet, and playing music goes on | Heard on a real iPhone and an Android phone |
| Look | Two looks picked from the OS (`AppLook`): Liquid Glass on iOS 26 and later (`AppGlass`: blur with a colour boost, tint, a rim lit top-left; the iOS 26 tab bar `GlassTabBar` with icon-only tabs, a sliding lens, drag to switch and the quick note button in its middle; round and pill buttons, filled buttons, segmented controls, notices and sheets), the classic look on older iOS and Android; content cards stay solid | Android device check |
| Android look | Android wears Material's own shapes (`AppSystemLook`, `context.android`; the app layer only, the design kit is unchanged): a full-width navigation bar with labels and a pill on the picked tab, a plain back arrow with the title beside it, icon buttons with no circle, a rounded-square add button, a ripple, and Back returning to Overview before it leaves the app. Still no shadows. Left out there: Apple Pay, the iPhone backup switch, Sign in with Apple. The home screen widget is offered at 4x2 and 2x2 (`PennyWidget`, `PennySmallWidget`) and shrinks to one row |
| Permission texts | iOS shows them in English or Vietnamese (`ios/Runner/<language>.lproj/InfoPlist.strings`, Vietnamese for any other language, as in the app). They follow the iPhone's language, not the one picked in Penny: setting the app's own `AppleLanguages` was tried and changed nothing. `Info.plist` must still hold every key | Seen on a real iPhone |
| Android channels | `penny/permissions` tells whether a permission was refused, so the guide to Settings shows on Android too; Android never says "refused for good", so a refusal is remembered. `penny/inbox` hands over receipts shared from another app (`PennyInbox.kt`, at most 10 pictures of 20 MB). `penny/text` reads bills and receipts on the phone with ML Kit (`PennyTextChannel.kt`, the Latin model inside the app, about 11 MB per processor type), with the same answers as Apple Vision on iOS. `penny/photos` saves the payment QR to `Pictures/Penny` through MediaStore (Android 10 and later; older phones answer "denied"). The ledger is kept out of Android backups and phone-to-phone copies (`allowBackup`, `data_extraction_rules.xml`) |
| Quick note, bills §2.11 | Quick note chat, voice input, category prediction, bill reading, second Firebase app for Gemini, on by default with a switch | Live Gemini calls, App Check on a real iPhone, real shop bills, speech on real phones |
| Release | — | Firebase projects, App Store Connect, privacy policy, TestFlight |

### Phase 1 – Core ledger (weeks 1–5)

#### Week 1 – Foundation + spikes

- [ ] `git init`, GitNexus index, `.gitignore` (never commit the prod `GoogleService-Info.plist`)
- [ ] `flutter create` (iOS only), dev/prod flavors ↔ 2 Firebase projects `penny-dev` / `penny-prod`
- [ ] Firebase: Auth, Firestore (offline), Storage, App Check (App Attest; debug provider in dev)
- [ ] Folder layout from §2.2, theme (light/dark), go_router, logger
- [ ] drift setup: schema v1 mirroring §3, migration test harness
- [ ] `app/theme/motion.dart`: duration + curve tokens, Reduce Motion helper, haptics helper (§2.7)
- [x] Wire the design kit: `system_design` + `system_design_core`
- [ ] Basic security rules + emulator tests
- [ ] **Spikes on a real device** (record results in `docs/spikes.md`):
  - VCB / VietinBank / MoMo URL schemes open the app on a real phone
  - What the 3 apps share for a receipt (image / text / PDF), and whether it includes a transaction code + time
  - Photograph 10–20 real shop QRs: do they carry tags 54 / 59, which networks they use
  - iOS Limited Photos access: can the app create and fill a "Penny" album (§2.6)?
  - Firebase AI Logic with no signed-in user: does App Check alone work, and what does the per-user rate limit need (§2.3)

#### Week 2 – Storage mode, sign-in & account

- [ ] First-launch screen: "Only on this device" / "Sync to the cloud"; `StorageMode` stored in shared preferences
- [ ] Local mode: seed the same default categories + 11 wallets (6 accounts, 5 credit lines) into drift (same fixed IDs)
- [ ] Sign in with Google + Apple (nonce)
- [ ] Account linking in Settings, handle `account-exists-with-different-credential`
- [ ] Seed on sign-up: the 13 + 4 default categories (§3) + 11 wallets (batch, fixed IDs)
- [x] Cloud Function `deleteUserData` + deletion flow (Apple re-auth → revoke → delete)
- [x] Sign out

#### Week 3 – Face ID + server challenge (§2.1)

- [x] `SecureEnclavePlugin` (Swift, MethodChannel): `createKey` / `sign` / `deleteKey` / `verifyLocal` — real-device test still to do
- [x] Cloud Functions `issueChallenge`, `verifySignature` (App Check enforced), `devUnlock` for listed accounts only — Token Creator IAM role and deploy still to do
- [ ] Rules require `deviceId` + `unlockedAt` claims; emulator tests: missing claim / claim older than 30 days / reused challenge / expired challenge are all denied
- [ ] Lock screen: online → server; offline → local verify, read-only
- [ ] Local mode: `local_auth` gate only, key not bound to biometrics (§2.3)
- [x] Invalidated key → re-sign in with Google/Apple → new key
- [ ] Server unit tests: valid / invalid signature / wrong `deviceId`
- [ ] Motion §2.7 #1–2: unlock fade-through, failed-unlock shake + haptic

#### Week 4 – Transactions + categories

- [ ] Repository interfaces with `Cloud…` and `Local…` implementations; one shared test suite runs against both
- [ ] Idempotent `ensureMonth()` (on launch, on resume, before saving)
- [ ] Expense/income CRUD: category, wallet, date (`occurredAt`), note; transactions store `categoryName` / `categoryIcon`
- [ ] Monthly transaction list + simple expense/income/balance totals
- [ ] Categories: add / edit / hide
- [ ] Unit tests: `monthKey`, `ensureMonth` run twice gives the same result
- [ ] Motion §2.7 #3, #5–8, #16: balance count-up, + button container transform, save check + new row insert, swipe to delete with undo
- [ ] Add category screen; "This month and later" (default) / "This month only" scope (§1.2 #15, §3 custom categories); test: a category added with the default scope appears after `ensureMonth()` of the next month, a "this month only" one does not

#### Week 5 – Phase 1 build

- [ ] Statistics: donut by category for the month (`fl_chart`); the other chart types come in phase 3
- [ ] Theme mode in Settings → Giao diện: Tự động (follows the system) · Sáng · Tối; `ThemeMode` stored per device (`shared_preferences`), applied before the first frame so the lock screen never flashes the wrong theme; light ⇄ dark blend per §2.7 #17
- [ ] Empty states, errors, offline, 3-screen onboarding, app icon
- [x] ~~Encrypted export / import (`.penny`)~~ removed 2026-12-22 (local first; sync is the copy)
- [ ] Setting for OS backups (excluded by default: `isExcludedFromBackup` on iOS, `dataExtractionRules` on Android)
- [ ] "Delete all data on this device"
- [ ] Tests: migration interrupted halfway then retried gives no duplicates
- [ ] TestFlight (closed): bundle ID, Info.plist descriptions for Face ID and Photos add-only, privacy policy draft

### Phase 2 – Pay by QR (weeks 6–9)

#### Week 6 – QR scanning

- [ ] Payment QR reader (EMVCo TLV, any merchant account template, tags 54/59/62) + unit tests with real QRs from the spike
- [ ] Confirm screen: amount, category suggestion from `merchants/{bin_account}`, wallet, merchant name when tag 59 is missing
- [ ] Save as `pending` → save QR image (`gal`, add-only permission) + copy amount → open the bank app
- [ ] On resume → bottom sheet "Paid X đ to Shop Y?"
- [ ] Motion §2.7 #9: viewfinder corners close on a found QR + haptic

#### Week 7 – Fixed bills (§2.8)

- [ ] Fixed bills (§2.8): "Thêm hoá đơn cố định" screen (the only way to add), Settings → Hoá đơn cố định list, list under the viewfinder, "Từ ảnh" decode, `savedQrId` on the transaction
- [ ] Saved QR deadlines and reminders (§2.8): edit screen with QR image (view, Quét lại, Từ ảnh, account-change confirm), `ReminderScheduler`, notification actions Trả ngay / Đã trả, overdue repeat; tests for month-end clamp, paid skip, 64-alert cap (shares the §2.4 notification setup)

#### Week 8 – Receipt confirmation

- [x] Share Extension `PennyShare` + App Group, accepting images and text; Android share intent
- [ ] Shared receipt images kept as bill photos (§2.6)
- [ ] OCR (`google_mlkit_text_recognition`) → parse amount, time, transaction code per bank
- [ ] Matching (§1.1 #4) + dedupe via `receipts/{bankKey_txId}`
- [ ] "Needs confirmation" section
- [x] Unit tests: receipt parsers for the 3 apps, matching (0 / 1 / many results)
- [ ] Motion §2.7 #10: matched card collapses, list closes the gap

#### Week 9 – Daily budget + Phase 2 build

- [ ] Daily budget (§2.4): settings screen, Home row, threshold check after save, local notifications with once-per-day dedupe, permission on first enable
- [ ] Unit tests: threshold crossing (79% → 81% alerts once, a second save does not), excluded categories, past-date entries never alert
- [ ] Settings: device list (`devices`), sign out other devices
- [ ] End-to-end test with the 3 bank apps, in both modes
- [ ] TestFlight (open)

### Phase 3 – Smart & release (weeks 10–12)

#### Week 10 – Bill scanning + bill photos

- [ ] Capture/pick image, compress to ~1024px for AI (built, §2.11); keep 1600px + 320px thumbnail as the bill photo (§2.6)
- [ ] Bill viewer: Transactions → Bills grid, transaction detail with full-screen zoom, share, replace, delete
- [ ] "Penny" album: prompt after the first bill, setting, iOS `.readWrite` / Android MediaStore, sha256 dedupe, add-only fallback
- [x] `firebase_ai` structured output, category names of the month checked on return (§2.11)
- [ ] Review/edit screen → save + upload image to Storage (local mode: app documents folder)
- [x] Switch for Gemini in Settings, no consent sheet; on-device fallback (Apple Vision on iOS, ML Kit on Android, then `BillParser`, §2.11)
- [ ] Per-minute rate limit + GCP budget alert
- [ ] Motion §2.7 #11: still skeleton, status text steps, staggered rows

#### Week 11 – Statistics + advanced categories

- [ ] Chart picker (§2.5): donut, bars, by day, 6-month line (`fl_chart`); choice saved per device
- [ ] Comparison with the previous month
- [ ] Filter by wallet / category, search
- [ ] Categories: reorder, change icon/color, restore defaults, `hidden` / `archived`
- [x] Motion §2.7 #12–15: chart fade-through, chart entry, donut tap, month swipe

#### Week 12 – Export, migration, release

- [ ] Data export screen: CSV (UTF-8 BOM) and PDF report, range picker, "not encrypted" warning
- [ ] Local → cloud migration (idempotent upload), cloud → local migration

- [ ] Motion pass (§2.7): budget ring colour (#4), Reduce Motion on every screen, haptics on/off, profile-mode frame check on a low-end Android phone and an older iPhone
- [ ] Confirm the name in App Store Connect (check for duplicates), Bundle ID
- [ ] Privacy policy, App Privacy labels, `PrivacyInfo.xcprivacy`
- [ ] Info.plist: `NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription`, `NSPhotoLibraryAddUsageDescription`, `NSFaceIDUsageDescription`, `LSApplicationQueriesSchemes` `NSPhotoLibraryUsageDescription` (needed for the "Penny" album and for picking a bill from the library, §2.6)
- [ ] App Store screenshots, TestFlight, submit for review

---

## 5. v1.1 and later

As in the spec, plus:

- Screenshot scanning on return to the app (opt-in) — moved out of MVP
- Wallet balances (`balance` + `FieldValue.increment`)
- Daily Gemini quota via a Cloud Function, shipped with the Pro tier (IAP)

---

## 6. Remaining risks

| Risk | Mitigation |
|---|---|
| Deeplinks / receipt formats differ from expectations | Week 1 spikes before writing phase 2 code |
| Secure Enclave unavailable on the simulator | `devUnlock` for the accounts listed in `config/simulator`; real-device testing in week 3 |
| Offline writes rejected by rules at sync → data loss | Read-only offline; 30-day claim (§2.1) |
| Cloud Functions down / slow cold start → app cannot open | 5s timeout → local-verify unlock, read-only; `minInstances: 0` for cost, raise to 1 if cold starts hurt |
| Gemini cost | None: a separate project with no billing (§2.11); past its quota the phone reads alone |
| App Review | In-app account deletion, Sign in with Apple, clear permission descriptions; full Photos access asked only when the user turns the "Penny" album on |
| Bill photos fill the phone | 1600px JPEG ≈ 300 KB; Settings shows the space used and offers "remove photos older than 1 year" (v1.1) |
| Local mode: album photos reach iCloud / Google Photos | Album off by default in local mode; prompt and setting say so (§2.6) |
| Local mode: phone lost or app deleted → all data gone | Sign in and sync, or the optional OS backup; the mode screen says so plainly |
| Local mode: a bill photo leaves the device | Said in Settings and the chat's info, switch in Settings, on-device fallback (§2.11) |
| Two storage implementations drift apart | One repository test suite run against both `Cloud…` and `Local…` |
| Budget alert spam or a missed alert | Once per threshold per day, checked only after a save; the Home row shows the state even if notifications are denied |
| A CSV or PDF export leaks spending data | Warning before sharing; the files are not encrypted |
| Animations drop frames on low-end Android | Profile-mode check in week 12 (§2.7); first to cut: count-up (#3) and stagger (#11), which fall back to a cross-fade |
| A phase runs late | Its last week's extras move to the next phase and the build still ships; in phase 3, the 6-month chart and the PDF report move to v1.1 first |
