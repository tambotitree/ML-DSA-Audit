# Pattern 1 — Backend-for-Frontend (BFF) Opaque Session Gateway

## Context
Classical `Ed25519` or `ES256` JWTs (`~300–500 B`) fit comfortably inside an HTTP cookie. Under **NIST FIPS 204** and **IETF RFC 9964**, an `ML-DSA-65` signature is `3,309` raw bytes (`4,412` characters after `base64url` encoding), pushing a complete JWT past **4.5 KB**. Browsers enforcing **RFC 6265** silently discard individual cookies over **4,096 bytes**, causing invisible, infinite login loops.

## Architecture

```text
+-----------+   Cookie: sid=<32-byte random ID>   +-------------+   Authorization: Bearer <4.5 KB ML-DSA JWT>   +---------------+
|  Browser  |  <===============================>  | BFF Gateway |  ===========================================>  | Internal APIs |
+-----------+   HttpOnly; Secure; SameSite=Lax    +------+------+   (16-32 KB internal header buffers)           +---------------+
                                                         |
                                                         v
                                               +-------------------+
                                               | Session Store     |
                                               | (Redis / DynamoDB)|
                                               | sid -> ML-DSA JWT |
                                               +-------------------+
```

## Implementation Rules
1. **Browser boundary:** Issue a `32`-byte cryptographically random session identifier (`43` base64url chars) with `HttpOnly; Secure; SameSite=Lax; Path=/`.
2. **Token storage:** Keep RFC 9964 `ML-DSA` access and refresh tokens exclusively in the server-side session store behind the BFF.
3. **Upstream forwarding:** The BFF attaches `Authorization: Bearer <ML-DSA JWT>` only on internal server-to-server hops where header buffers are configured to `16–32 KB`.
4. **Revocation:** Deleting a session key in the store revokes browser access immediately—no waiting for JWT expiry.

## Verify
Run [`../blueprints/01_bff_opaque_cookies/check_cookie_budget.sh`](../blueprints/01_bff_opaque_cookies/check_cookie_budget.sh) against your login endpoints to flag any cookie that would cross `4,096 B` under `ML-DSA-65`.
