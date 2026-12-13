# Listing text

Paste-ready text for App Store Connect and Google Play Console. Character counts are checked
against each field's limit. Replace `SUPPORT_EMAIL` and `WEBSITE_DOMAIN` first.

Rules this text follows:

- No other platform is named in the App Store text (Apple rejects listings that mention Android).
- No brand names of other companies in keywords or text (Guideline 2.3.7, 5.2.1).
- No claim the app can't back up: "on your phone" is true for images and scan text
  (AGENTS.md §6); account features are described as optional.
- The Arabic text should be read by a native speaker before it is submitted.

## App Store (English, primary language: English (U.S.))

| Field | Limit | Text |
|---|---|---|
| Name | 30 | `Renewly: Expiry Reminders` (25) |
| Subtitle | 30 | `Documents, warranties & subs` (28) |
| Primary category | | Productivity |
| Secondary category | | Utilities |
| Support URL | | `https://WEBSITE_DOMAIN/support` |
| Marketing URL | | `https://WEBSITE_DOMAIN/` |
| Privacy Policy URL | | `https://WEBSITE_DOMAIN/privacy` |
| Copyright | | `2026 Sufyan Kamil` (or the company name, if the developer account is an organization) |
| Price | | Free (tier 0), no in-app purchases |
| Availability | | All countries and regions |

**Keywords** (limit 100 characters, comma-separated, no spaces; Apple already indexes the words
in the name and subtitle, so they're not repeated):

```
passport,id,visa,insurance,receipt,subscription,bill,tracker,expiration,renew,licence,cancel
```

(92 characters)

**Promotional text** (limit 170; can be changed any time without a new version):

```
Never miss a passport, warranty or subscription renewal again. Renewly reminds you early, remembers where the original is kept, and keeps your scans on your phone.
```

(163 characters)

**Description** (limit 4000):

```
Renewly reminds you before anything expires or renews, and remembers where each one is.

Passports, ID cards, residence visas, insurance, warranties, receipts and subscriptions all live in one place, with a reminder well before the date that matters. No account needed: open the app and add your first item in seconds.

KNOW WHAT YOU PAY, AND HOW TO STOP PAYING
• Track every subscription with its price, billing cycle and next renewal date
• See your monthly and yearly total at a glance
• Save where you subscribed, the card label you pay with, and the steps or link to cancel
• Get a reminder before a free trial turns into a paid plan

KNOW WHEN IT EXPIRES, AND WHERE THE ORIGINAL IS
• Keep documents, warranties and receipts with their issue and expiry dates
• Note where the original is kept: the drawer, the safe, the folder
• Group items by the person they belong to, so the whole household is covered

REMINDED EARLY ENOUGH TO DO SOMETHING ABOUT IT
• Choose when to be reminded: weeks or days before, or on the day
• Reminders are scheduled on your phone and work offline
• Home shows what's coming up this week and what needs attention

SCAN IT, CHECK IT, DONE
• Scan a document or receipt with the camera
• Text is read on your phone, and Renewly suggests the title and dates for you to check
• Optional AI reading for signed-in users: only the scan's text, with ID and card numbers removed first, is sent to read the fields. Images never leave your phone.

PRIVATE BY DEFAULT
• Your document images and scanned text stay on this phone
• No ads, no analytics, no tracking
• Lock the app with Face ID or your passcode
• Back up to your own iCloud Drive, and export your data whenever you like

OPTIONAL ACCOUNT
Create a free account to sync your items between your devices, use AI reading, and share chosen items with your family: up to six people, each sharing only what they choose, read-only for the others. You can delete your account in Settings at any time.

Renewly is available in English and Arabic.

Questions or ideas? Write to SUPPORT_EMAIL.
```

**What's New in This Version** (1.0): App Store Connect doesn't ask for it on the first version.

## App Store (Arabic)

Add the Arabic localization in App Store Connect (App Information → Localizable Information).

| Field | Limit | Text |
|---|---|---|
| Name | 30 | `Renewly: تذكير بالانتهاء` (24) |
| Subtitle | 30 | `مستندات وضمانات واشتراكات` (25) |
| Support, marketing, privacy URLs | | Same as English, until the site has Arabic pages |

**Keywords** (App Store Connect counts these in bytes for some scripts; if it refuses the list,
drop words from the end):

```
جواز,هوية,إقامة,تأمين,فاتورة,إيصال,اشتراك,تجديد,رخصة,إلغاء
```

**Promotional text**:

```
لن يفوتك تجديد جواز سفر أو ضمان أو اشتراك بعد اليوم. يذكّرك Renewly مبكرًا، ويتذكر مكان حفظ الأصل، ويُبقي مسوحاتك على هاتفك.
```

**Description**:

```
يذكّرك Renewly قبل انتهاء أي شيء أو تجديده، ويتذكر مكان كل واحد منها.

جوازات السفر وبطاقات الهوية والإقامات والتأمين والضمانات والإيصالات والاشتراكات، كلها في مكان واحد، مع تذكير قبل الموعد المهم بوقت كافٍ. لا حاجة إلى حساب: افتح التطبيق وأضف أول عنصر خلال ثوانٍ.

اعرف ما تدفعه، وكيف تتوقف عن الدفع
• تابع كل اشتراك بسعره ودورة فوترته وموعد تجديده القادم
• شاهد إجماليك الشهري والسنوي بنظرة واحدة
• احفظ مكان الاشتراك، ووصف البطاقة التي تدفع بها، وخطوات الإلغاء أو رابطه
• احصل على تذكير قبل أن تتحول الفترة التجريبية المجانية إلى اشتراك مدفوع

اعرف متى ينتهي، وأين الأصل
• احفظ المستندات والضمانات والإيصالات مع تواريخ الإصدار والانتهاء
• دوّن مكان حفظ الأصل: الدرج أو الخزنة أو الملف
• رتّب العناصر حسب صاحبها، ليشمل التطبيق أفراد المنزل كلهم

تذكير مبكر بما يكفي لتتصرف
• اختر موعد التذكير: قبل أسابيع أو أيام، أو في اليوم نفسه
• تُجدوَل التذكيرات على هاتفك وتعمل دون اتصال
• تعرض الشاشة الرئيسية ما هو قادم هذا الأسبوع وما يحتاج إلى انتباهك

امسح، راجع، انتهيت
• امسح مستندًا أو إيصالًا بالكاميرا
• يُقرأ النص على هاتفك، ويقترح Renewly العنوان والتواريخ لتراجعها
• قراءة اختيارية بالذكاء الاصطناعي للمستخدمين المسجلين: يُرسَل نص المسح فقط بعد حذف أرقام الهوية والبطاقات منه. الصور لا تغادر هاتفك أبدًا.

خصوصيتك أولًا
• صور مستنداتك ونصوص المسح تبقى على هذا الهاتف
• بلا إعلانات ولا تحليلات ولا تتبّع
• اقفل التطبيق ببصمة الوجه أو رمز الدخول
• انسخ بياناتك احتياطيًا إلى iCloud Drive الخاص بك، وصدّرها متى شئت

حساب اختياري
أنشئ حسابًا مجانيًا لمزامنة عناصرك بين أجهزتك، واستخدام القراءة بالذكاء الاصطناعي، ومشاركة عناصر تختارها مع عائلتك: حتى ستة أشخاص، يشارك كل منهم ما يختاره فقط، ويراه الآخرون للقراءة فقط. يمكنك حذف حسابك من الإعدادات في أي وقت.

يتوفر Renewly باللغتين العربية والإنجليزية.

أسئلة أو أفكار؟ راسلنا على SUPPORT_EMAIL.
```

## Google Play

Same story, Play's fields. Store listing → Main store listing (English (United States) default,
Arabic as a translation).

| Field | Limit | English | Arabic |
|---|---|---|---|
| App name | 30 | `Renewly: Expiry Reminders` | `Renewly: تذكير بالانتهاء` |
| Short description | 80 | `Reminds you before documents, warranties and subscriptions expire or renew.` (75) | `يذكّرك قبل انتهاء المستندات والضمانات والاشتراكات أو تجديدها.` |
| Full description | 4000 | The App Store description, with "iCloud Drive" replaced by "Google Drive" and "Face ID or your passcode" by "your fingerprint, face or screen lock" | Same, translated the same way |
| App category | | Productivity | |
| Tags | | Productivity, Organizer, Reminders (pick from Play's list) | |
| Email | | `SUPPORT_EMAIL` | |
| Website | | `https://WEBSITE_DOMAIN/` | |
| Privacy policy | | `https://WEBSITE_DOMAIN/privacy` | |
| Price | | Free (a Play app set to free can never become paid; a later premium plan must be in-app) | |
| Countries | | All | |

Graphic assets Play needs on top of screenshots:

- App icon 512 × 512 PNG, 32-bit with alpha, up to 1 MB (export from `app/assets/icon/icon.png`)
- Feature graphic 1024 × 500 JPEG or 24-bit PNG, no alpha: the icon and the line "Never miss a renewal again." on the brand teal; keep text away from the edges
