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
| 9 | VietQR tag 59 (merchant name) | Personal-account QRs often **lack** tag 59, or carry the account holder's name. | No tag 59 → user types the name once, saved in `merchants/{bin_account}`. Check CRC tag 63 to reject bad QRs. |
| 10 | Bank deeplinks | Spec assumes no prefill is possible. | Week 1 spike: try VietQR's iOS deeplink list (`dl.vietqr.io/pay?app=...&ba=...&am=...`) — some apps may prefill account + amount. If not, keep save-QR-image + clipboard. |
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
   ├──▶ firebase_ai (bill scan; in local mode only after consent, §2.3)
   ├──▶ MethodChannel ──▶ Swift: SecureEnclavePlugin (cloud mode)
   └──▶ App Group ◀── PennyShare (Share Extension)

Cloud Functions (cloud mode only): issueChallenge · verifySignature · deleteUserData (MVP) · geminiQuota (v1.1)
```

### 2.1 Face ID with a server challenge

The server only opens data to a session signed by the Secure Enclave key of a device still listed in `devices`. After signing, the server exchanges the signature for a **custom token**. Firestore rules check the claims in that token.

```text
App                      Cloud Functions                 Firestore
 │ (0) Google/Apple sign-in, first time: createKey ─▶ devices/{deviceId}.publicKey
 │──(1) issueChallenge(deviceId)──▶│──(2) challenges/{id} {uid,deviceId,exp 60s}──▶
 │◀──────(3) {challengeId, nonce}──│
 │ (4) Face ID → SE signs nonce
 │──(5) verifySignature(id, sig)──▶│ (6) read + mark used (transaction), verify
 │◀──(7) custom token {deviceId, unlockedAt}
 │ (8) signInWithCustomToken ─────────────────────────▶ rules read claims
```

| Step | Who | Detail |
|---|---|---|
| 0 | `SecureEnclavePlugin.createKey` | EC P-256, `kSecAttrTokenIDSecureEnclave`, `.privateKeyUsage` + `.biometryCurrentSet`. Public key exported as X9.63 (65 bytes) → server converts to SPKI/JWK to verify. Rules allow creating `devices/{deviceId}` when signed in with `google.com` / `apple.com`. |
| 1–3 | `issueChallenge` (callable, App Check enforced) | Checks `devices/{deviceId}` exists. 32-byte random nonce. `challenges/` is top-level; rules **deny clients** read/write. |
| 4 | `SecureEnclavePlugin.sign` | `ecdsaSignatureMessageX962SHA256` → DER signature. Invalidated key (Face ID re-enrolled) → distinct error → re-sign in with Google/Apple → `deleteKey` + `createKey`. |
| 5–6 | `verifySignature` | In a transaction: challenge matches `uid` + `deviceId`, not `used`, not expired → mark `used`. `crypto.verify('sha256', nonce, publicKey, sig)`. |
| 7 | `verifySignature` | `createCustomToken(uid, {deviceId, unlockedAt})`. Needs the **Service Account Token Creator** IAM role on the Functions service account. |
| 8 | Firestore rules | Every path under `users/{uid}` (except `devices`) requires `request.auth.token.deviceId != null` and `unlockedAt` within the last **30 days**. |

| Situation | Handling |
|---|---|
| App opened online | Steps 1–8, on every launch / resume after 5 minutes |
| App opened offline | Face ID signs a local nonce, verified with the on-device public key → UI opens, **cache read-only**; writes wait until online with a fresh token |
| Sign out another device | Delete `devices/{deviceId}` → that device cannot get new challenges; its old token dies within 30 days (or `revokeRefreshTokens(uid)` to cut every device now) |
| Development on the simulator | No Secure Enclave → `devUnlock` function **deployed to `penny-dev` only**, returns a token without a signature |

**Why block writes offline:** Firestore evaluates pending writes at sync time. If the token then lacks valid claims, the writes are **permanently rejected** and data is lost. A 30-day claim + read-only offline removes that risk.

In local-only mode none of §2.1 runs: see §2.3.

### 2.2 Folder layout

```text
penny/
  lib/
    app/            router (go_router), theme (tokens, motion.dart), bootstrap, flavor config
    core/           logger, errors, constants, firebase init, month_key, db/ (drift schema + migrations)
    features/
      storage_mode/ first-launch choice, StorageMode provider, cloud ⇄ local migration
      backup/       local mode: encrypted export / import
      auth/         Google + Apple, linking, account deletion
      lock/         Face ID + server challenge, lock screen
      categories/   templates, ensureMonth, category management
      wallets/      seeded wallets
      transactions/ CRUD, list, "Needs confirmation"
      qr_pay/       scanner, VietQR parser, confirm screen, deeplinks
      receipt/      Share Extension intake, OCR, transaction matching
      bill_scan/    capture/compress, Gemini, review screen
      bills/        bill photo storage, thumbnails, in-app viewer, "Penny" album (§2.6)
      stats/        overview, charts (donut / bars / by day / 6 months), comparison, filters
      saved_qr/     saved QR list, due-day reminders (§2.8)
      budget/       daily limit, threshold check after each save, local notifications
      settings/
  ios/
    Runner/SecureEnclavePlugin.swift
    PennyShare/     Share Extension (images + text)
  functions/        TypeScript: issueChallenge, verifySignature, deleteUserData, devUnlock (dev only)
  firebase/         firestore.rules, storage.rules, firestore.indexes.json
  docs/
```

Each feature exposes only its public surface (repository interface + providers); no feature imports another feature's `data/`. Each repository has two implementations, `Cloud…Repository` (Firestore) and `Local…Repository` (drift); only the `storage_mode` provider chooses between them.

