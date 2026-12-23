# CampusConnect: Known Technical Debt, Limitations & Engineering Trade-Offs

---

## 1. Engineering Transparency Declaration

This document tracks the current architectural trade-offs and remaining production-hardening items on `production-release`.

---

## 2. Current Implementation Status vs. Remaining Limitations

| Area | Current State in Codebase | Notes / Remaining Work |
| :--- | :--- | :--- |
| **1. Email Verification & Password Reset** | **Implemented:** Institutional email allow-list (`ALLOWED_COLLEGE_EMAIL_DOMAINS`), verification link on signup, and single-use salted-hashed OTP over SMTP (`EmailService`). | Requires live SMTP credentials (`SMTP_HOST`, `SMTP_USER`, `SMTP_PASSWORD`) in production. |
| **2. Database & Migrations** | **Implemented:** HikariCP + Flyway versioned migrations (`V1`–`V3`); strict production fails fast without H2 fallback. | Managed MySQL instance required in production (`MYSQL_URL`, `MYSQL_USER`, `MYSQL_PASSWORD`). |
| **3. Media Upload Storage** | **Implemented:** `ImageIO` magic-byte validation, re-encoding, per-user quota (`user_uploads`), and `StorageService` (`S3StorageService` / `LocalDiskStorageService`). | Requires S3-compatible bucket env vars (`S3_BUCKET`, `S3_ENDPOINT`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`) in production. |
| **4. In-Memory Rate Limiter & Sessions** | **Single-Node:** `RateLimiter` and `HttpSession` state live in JVM memory. | Multi-instance horizontal scaling requires externalizing sessions and rate-limit counters (Phase 5). |
| **5. SQL `LIKE` Search & Unbounded Lists** | Event keyword search uses SQL `LIKE` and some admin lists are not yet paginated. | Planned for `EXPLAIN` query plan verification and pagination pass in Phase 5. |
| **6. Live QR Code Attendance Scanning** | Attendance tracking uses role-governed rosters and CSV exports. | Encrypted QR ticket scanning remains a future enhancement. |
