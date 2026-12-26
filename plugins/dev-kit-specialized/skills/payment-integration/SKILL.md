---
name: payment-integration
description: "Use for payment integration: gateways, checkout, subscriptions, webhooks, refunds and chargebacks, PCI DSS, PSD2/PSD3 and instant payments."
---

# Payment Integration

Facts checked 26 December 2026. Confirm regulatory points with the acquirer, a QSA or counsel.

## PCI DSS

- Version 4.0.1. The requirements that were future-dated have applied since 31 March 2025.
- E-commerce payment pages need script inventory and integrity (6.4.3) and tamper detection (11.6.1). SAQ A no longer lists them, but instead requires confirming that the site is not susceptible to script attacks, which covers the page that embeds the iframe.

## EU

- PSD3 and the Payment Services Regulation were adopted (Parliament, 15 December 2026); publication in the Official Journal was still pending. The PSR applies 21 months after entry into force. PSD2 rules apply until then.
- Instant credit transfers: euro-area providers must send them and verify the payee since 9 October 2025; non-euro-area dates fall in 2027.

## Traps

- Send an idempotency key on every create or capture, and reuse it on retry.
- Verify webhook signatures on the raw body. Expect duplicates and out-of-order delivery; fetch the object before acting.
- A redirect back to the site is not proof of payment; the webhook or a server-side lookup is.
- Store money as integers in minor units, and do not assume two decimals for every currency.
- Never let card numbers reach your servers or logs; use the provider's hosted fields or checkout.
