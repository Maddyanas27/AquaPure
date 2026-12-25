# AquaPure — Califnco Round 1 Technical Assignment

E-commerce water purifier app (customer + dealer), admin panel, and daily Instagram automation.

## Structure

| Folder | What |
|---|---|
| `mobile_app/` | Flutter Android app (customer + dealer), package `com.califnco.aquapure` |
| `admin_panel/` | Next.js admin panel, deployed on Vercel |
| `automation/` | n8n + WAHA (Docker) for daily Instagram / WhatsApp Status posting |
| `seed_data/` | 50+ product catalogue and seeding scripts |

## Stack

| Purpose | Choice |
|---|---|
| Mobile app | Flutter (Android), Riverpod |
| Admin panel | Next.js on Vercel |
| Database & Auth | Firebase Auth (Email/Password) + Firestore, project `aquapure-califnco-app`, location `asia-south1` |
| Product images | Free stock photos (Unsplash/Pexels), hosted on Cloudinary |
| Payments | Razorpay Test Mode, client-only checkout |
| Push notifications | Firebase Cloud Messaging |
| Maps | OpenStreetMap |
| Automation | n8n (Docker) |

## Decisions

- **Dealers** apply in the app (business name, GST); the account stays pending until an admin approves or rejects it.
- **Admin**: one fixed admin account, role `admin` in Firestore.
- **Wholesale price**: each product stores its own `dealerPrice` next to its retail `price`; the admin can edit both.
- **Bulk orders**: dealers must order at least a minimum quantity of each product, set per product.
- **Service booking**: installation, repair/complaint, filter change/AMC; the customer picks the location on an OpenStreetMap map.
- **Payments**: client-only Razorpay checkout with the test key ID; payment is not verified on a server.
- **Code**: one GitHub repo containing all folders; Vercel deploys `admin_panel/`.
