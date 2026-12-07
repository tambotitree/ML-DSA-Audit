# Blueprint 1 — Backend-for-Frontend (BFF) + 32-Byte Opaque Session Cookies

**Problem:** Under **RFC 6265**, browsers silently drop any individual `Set-Cookie` header exceeding **4,096 bytes**. A single RFC 9964 **ML-DSA-65** JSON Web Token (`3,309 B` raw → `4,412 B` base64url + header/claims ≈ **4.5 KB+**) exceeds that ceiling and triggers silent, infinite login loops.

**Fix:** Stop storing signed tokens inside browser cookies altogether.

```text
Browser  <--[ Cookie: sid=<32-byte random ID> (HttpOnly, Secure, SameSite=Lax) ]-->  BFF Gateway
                                                                                         |
                                               [ Authorization: Bearer <4.5 KB ML-DSA JWT> ]
                                                                                         v
                                                                                Internal APIs
```

### Why This Leaves Your Architecture Stronger
1. **Zero RFC 6265 collision:** A 32-byte base64url random session ID is `43` characters — 100× below the `4,096`-byte ceiling.
2. **Instant server-side revocation:** Delete the Redis/DynamoDB session record to log out a user immediately.
3. **Zero browser JavaScript token exposure:** XSS can no longer exfiltrate long-lived signed JWTs from `localStorage`.

### Audit Your Current Cookie Budgets

Run the read-only probe below against any login or app URL to measure current `Set-Cookie` byte sizes and see whether migrating those cookies to ML-DSA-65 would cross the 4,096-byte browser wall:

```bash
./blueprints/01_bff_opaque_cookies/check_cookie_budget.sh https://yourdomain.com
```
