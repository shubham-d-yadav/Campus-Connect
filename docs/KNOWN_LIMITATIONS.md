# CampusConnect: Known Technical Debt, Limitations & Engineering Trade-Offs

---

## 1. Engineering Transparency Declaration

Every software system involves deliberate trade-offs between architectural complexity, development velocity, and resource constraints. To demonstrate mature engineering judgment during academic project evaluations, this document catalog’s the **real, unvarnished technical limitations** of CampusConnect.

---

## 2. Inventory of Architectural Limitations

| Limitation | Current State in Codebase | Engineering Trade-off & Why | Production Requirement for Scale |
| :--- | :--- | :--- | :--- |
| **1. Email Verification** | New accounts become immediately active upon registration without email verification. | Avoids dependency on external SMTP relays (Gmail/SendGrid) during offline development and viva demos. | Integrate JavaMail API with college SMTP relay (`@ltce.in` verification). |
| **2. Self-Service "Forgot Password"** | No automated password reset via email link or OTP. | Requires active SMTP service and secure time-limited token storage table. | Implement password reset token table with 15-minute expiration and SHA-256 hashed tokens. |
| **3. Live QR Code Attendance Scanning** | Attendance tracking relies on role-governed CSV manifests exported to Faculty Coordinators. | Complex mobile camera web APIs and thermal printer hardware were out of scope for Phase 1. | Add ZXing QR generator to render encrypted registration QR codes on student tickets. |
| **4. Real-time Capacity Push (WebSockets)** | Event seat availability updates upon page load or manual refresh. | WebSocket / SSE connections add server thread overhead and connection statefulness. | Implement SSE (Server-Sent Events) or lightweight polling for high-demand ticket drops. |
| **5. Local File Upload Storage** | Uploaded event posters are stored in `WebContent/images/`. | Avoids external cloud storage costs (AWS S3/Cloudinary) during academic prototyping. | Offload file uploads to an S3-compatible object store with pre-signed upload URLs. |
| **6. SQL `LIKE` Pattern Matching for Search** | Event search uses `LOWER(title) LIKE ? OR LOWER(short_description) LIKE ?`. | Fully supported across both MySQL and H2 without database-specific syntax differences. | Upgrade to MySQL `FULLTEXT` indexing or Elasticsearch when event catalog exceeds 20,000 items. |
| **7. Ephemeral Disk in Cloud Containers** | If deployed to free-tier cloud containers (like Render) with embedded H2, data resets on container sleep. | Embedded H2 is designed for zero-config local viva demos; production requires managed MySQL. | Attach persistent cloud volume or provision a managed MySQL instance (AWS RDS / Render MySQL). |

---

## 3. Recommended Future Roadmap (Version 2.0)

```mermaid
flowchart TD
    A["CampusConnect V1.0 (Current)<br/>- Java 17 / Servlet 4.0 / JDBC<br/>- HikariCP / MySQL / H2<br/>- Pessimistic Concurrency Engine<br/>- PBKDF2 / CSRF / RBAC"] --> B["CampusConnect V2.0 (Roadmap)<br/>- Institutional Email OTP (@ltce.in)<br/>- ZXing QR Code Ticket Scanning<br/>- AWS S3 Poster Storage<br/>- Faculty Incharge Approval Tier<br/>- PWA Mobile Push Notifications"]

    style A fill:#e8f5e9,stroke:#388e3c,stroke-width:2px
    style B fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
```

1. **Institutional Domain Enforcement:** Restrict student signups strictly to `@ltce.in` email addresses with OTP verification.
2. **Encrypted QR Code Tickets:** Render a dynamic QR code on `/my-registrations` containing an HMAC-SHA256 signature of `userId + eventId + timestamp` for physical venue check-in.
3. **Faculty Incharge Multi-Tier Approval:** Introduce a `FACULTY_COORDINATOR` role where student chapter events remain in `'Pending Approval'` until digitally signed off by Dr. Chaitrali Chaudhari or respective faculty advisors.
