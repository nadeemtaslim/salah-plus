# Privacy Policy, Terms & Infrastructure Notes — SALAH PLUS

## 1. Strict Free Forever Policy
- **100% Free Forever.** No subscriptions, no in-app purchases, no advertisements, no ad SDKs, no sponsored content, and no mandatory account creation or login.
- **No Data Selling.** Salah Plus does not sell, rent, or trade personal information.

## 2. Data Stored Locally on Device
By default, all personal data stays solely on the user's device inside private app storage (`SQLite` + `SharedPreferences`):
- Selected language, city/coordinates, calculation method, and theme preferences.
- Saved local masjid timetables and imported schedules (private unless explicitly shared by the user).
- Bookmarks, private reflections/notes, daily prayer tracker, Qaza ledger, Tasbih counters, Hifz progress, and Zakat calculation history.

## 3. Permissions Used (All Optional Where Possible)
- **Notifications & Exact Alarms:** Only to fire prayer, Waqt, Azan, Jamaat, Leave-for-Masjid, and Ramadan alerts.
- **Location (Optional):** Only for Qibla direction and nearby search; manual city selection (including 20 Kolkata/West Bengal localities) always works offline without GPS.
- **DND Policy Access (Optional):** Only when the user enables Mosque Silent Mode.
- **Internet:** Only for optional downloads (full Hadith/Tafsir packs), streaming recitations, official Haramain broadcast links, and future verified mosque sync.

## 4. Data Deletion & Export
Users can export all personal data as JSON or permanently wipe all local data anytime inside **More → Privacy & Backup**.

## 5. Infrastructure Cost Estimate (For App Owner)
| Service | Free Tier / Cost | Notes |
|---|---|---|
| Core Offline App (Quran, Prayer, Qibla, Tasbih, Duas, Zakat) | **$0 / month** | Zero backend required. |
| Supabase / PostgreSQL (Mosque Directory & Admin Sync) | **$0/mo free tier** → ~$25/mo Pro at scale | Scales for thousands of verified mosques. |
| Cloudflare R2 / Object Storage (Audio & Offline Packs) | **$0/mo up to 10 GB** (zero egress!) | Recommended for hosting licensed Adhan/Quran MP3s. |
| Google Play Developer Account | **$25 one-time** | Required to publish on Google Play Store. |
| Domain & Privacy Hosting | **~$10–15 / year** | For Mosque Admin Portal & Privacy URL. |
| Optional Push Notifications (FCM) | **$0 / month** | Free for unlimited standard notifications. |

## 6. Release Signing Guide (`flutter build appbundle --release`)
```bash
keytool -genkey -v -keystore ~/salahplus-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias salahplus
```
Create `android/key.properties` (NEVER commit to git):
```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=salahplus
storeFile=/absolute/path/to/salahplus-release.jks
```
Update `signingConfigs` in `android/app/build.gradle.kts`, then run:
```bash
flutter build apk --release
flutter build appbundle --release
```
