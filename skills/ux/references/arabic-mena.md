# Arabic and Middle East markets

Read when a product ships in Arabic or to Egypt, Saudi Arabia or the UAE: numbers, dates and weeks, names, phones, addresses, payments, OTP, copy tone, typography, and bidi edge cases. The basic RTL and screen-reader rules are in `accessibility.md` section 6 and `content.md` section 3; this file goes beyond them. Researched 2026-11. Many market facts come from vendor pages, which are marked; treat them as hypotheses and confirm with native-speaker testing in each market.

## Contents

1. Numerals
2. Calendars, weeks and time
3. Names, phones and addresses
4. Payments and prices
5. Sign-in and OTP
6. Language and typography
7. Bidi edge cases
8. Culture and family
9. Not yet covered

## 1. Numerals

- Use the digits the user's locale gives you. Arabic uses Western (0-9) or Eastern Arabic (٠-٩) digits depending on the country, so don't hard-code either. ([Apple RTL](https://developer.apple.com/design/human-interface-guidelines/right-to-left), [W3C alreq](https://www.w3.org/TR/alreq/))
- Format numbers through the locale formatter, never by string concatenation. Machine strings (API payloads, URLs, SQL) always use ASCII digits. ([Android](https://developer.android.com/training/basics/supporting-devices/languages))
- Every numeric, phone and OTP field accepts both digit sets and normalises to ASCII before validating. A user typing ٠١٠ on an Arabic keyboard must not see "invalid number".
- Never mix the two digit sets on one screen ([Abdallah 2020](https://uxdesign.cc/testing-and-designing-for-arabic-speaking-users-acbe701b9fed)). The UAE government design system writes Western digits with comma separators ([UAE content](https://designsystem.gov.ae/ar/guidelines/content)); that's a choice for UAE government sites, not a rule for every market.
- Never reverse the digits inside a number. Sequences (progress, steps, ratings) follow the reading direction. ([Apple RTL](https://developer.apple.com/design/human-interface-guidelines/right-to-left))
- **Unverified**: the digit set iOS, Android and ICU return for ar-EG, ar-SA and ar-AE, and what UAE users prefer. Check on real devices before deciding a default.

## 2. Calendars, weeks and time

From [CLDR territory data](https://www.unicode.org/cldr/charts/latest/supplemental/territory_information.html):

| Market | Week starts | Weekend | Calendars in use |
|---|---|---|---|
| Egypt | Saturday | Fri–Sat | Gregorian, Coptic, Islamic |
| Saudi Arabia | Sunday | Fri–Sat | Gregorian, Islamic (Umm al-Qura) |
| UAE | Monday | Sat–Sun (Sharjah Fri–Sun) | Gregorian, Islamic (Umm al-Qura) |

- Take week start and weekend from the region, not the language (`Intl.Locale.prototype.getWeekInfo()` on web, with a fallback for older browsers; [MDN](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Intl/Locale/getWeekInfo)). Let the user change week start in settings. Weekly goals, streaks and reports depend on it.
- Saudi: offer the Hijri date (`islamic-umalqura`) as an option next to Gregorian. Umm al-Qura is the civil calendar; religious dates like the start of Ramadan can differ by a day, so don't announce them from it. **Unverified**: whether Saudi users expect Hijri by default.
- Month names: use the Latin-derived names (يناير، مايو، سبتمبر) that most countries use, not the Levantine/Iraqi names (كانون الثاني، أيار) for everyone ([Abdallah 2020](https://uxdesign.cc/testing-and-designing-for-arabic-speaking-users-acbe701b9fed)). Locale formatters for ar-EG, ar-SA and ar-AE give the right ones; check on device.
- Ramadan changes daily rhythm. Sources disagree on when people use apps (one reports evening peaks after iftar, another daytime use), so treat reminder timing in Ramadan as something to test, and let users set quiet hours. Prayer times: let users set quiet hours; don't guess.

## 3. Names, phones and addresses

- One full-name field plus an optional "what should we call you". Arabic names can have several parts (father's and grandfather's names, kunya like "أبو عمر"). Don't require a family name, don't force uppercase, and don't assume family members share a surname. ([W3C names](https://www.w3.org/International/questions/qa-personal-names))
- Ask for gender directly if it's needed (for example for Arabic grammar), never through titles that reveal marital status. ([W3C names](https://www.w3.org/International/questions/qa-personal-names))
- Phones: a country picker defaulting to the user's region, accept the domestic form with the leading 0, store E.164, and validate with libphonenumber, not hand-written patterns. Mobile forms (vendor pages, unverified): Egypt `+20 1X` + 8 digits ([sent.dm](https://sent.dm/resources/EG)), Saudi `+966 5` + 8 digits, UAE `+971 5X` + 7 digits.
- Addresses: Saudi shipments need a National Address short code (4 letters + 4 digits) from 2026-01-01 ([Quiqup](https://www.quiqup.com/post/ksa-national-address-requirement-ecommerce-2026), vendor). Egypt and UAE: make postal code optional and add a landmark field (**unverified**, no source found).

## 4. Payments and prices

- Mobile subscriptions go through Apple and Google in-app purchase. Store prices in these storefronts include VAT. On web checkout show the final VAT-inclusive price and say so ("شامل ضريبة القيمة المضافة"). Rates (secondary sources, **unverified** against tax authorities): Saudi 15%, UAE 5%, Egypt 14%.
- Never write a currency by name alone: "ريال" and "دينار" belong to several countries. Use the locale formatter's symbol or the ISO code ([Abdallah 2020](https://uxdesign.cc/testing-and-designing-for-arabic-speaking-users-acbe701b9fed)).
- Saudi web checkout: lead with mada, Apple Pay and STC Pay ([Coda](https://www.coda.co/market-guides/saudi-arabia/), vendor; shares vary by source).
- Egypt: card ownership is low. Offer wallets and Fawry for one-off or prepaid plans; recurring billing needs a card or a wallet that supports it ([dLocal](https://dlocal.com/payment-processors-in-africa-and-middle-east/egypt-payment-methods-processors-ecommerce-market/), vendor; shares conflict widely between sources).

## 5. Sign-in and OTP

- WhatsApp OTP is common in the region; keep SMS as a fallback and a resend path, since WhatsApp OTP fails when the number has no WhatsApp account. Sources disagree on which delivers better.
- Say where the code goes ("We sent a code to WhatsApp on +20…"). WhatsApp OTP needs Meta's authentication template; one-tap autofill is Android only, iOS 26+ autofills from the notification, older iOS gets copy-code. ([Meta](https://developers.facebook.com/docs/whatsapp/business-management-api/authentication-templates))
- OTP fields accept both digit sets and stay LTR so digits keep their order.

## 6. Language and typography

- Core UI in simple, neutral Modern Standard Arabic, addressing the user directly in the second person, without mixing formal and casual registers on one screen. The UAE government content guide is the most detailed public Arabic style guide ([UAE content](https://designsystem.gov.ae/ar/guidelines/content)); its tone is institutional, so a family app will want warmer wording within the same rules. Legal, billing and consent text in MSA. Marketing and celebratory copy can use the market's dialect (Egyptian for Egypt, a light Gulf tone for Saudi and UAE) if the product decides to; record it as a brand decision. ([translated.com](https://translated.com/resources/arabic-dialect-localization-choices), vendor)
- Start in the device language, and offer a language switch at sign-up and in settings ([Palkó 2018](https://uxplanet.org/24-tips-for-designing-an-arabic-app-7f0a8cc9d9ab)).
- Punctuation: Arabic comma (،), semicolon (؛) and question mark (؟); « » for quotes; "و" instead of "&". Spell an acronym out in Arabic first, then give the English acronym. Few exclamation marks; no sarcasm or wordplay, which translates badly. ([UAE content](https://designsystem.gov.ae/ar/guidelines/content))
- Arabic strings can run about 25–30% longer than English; leave room, and let buttons wrap to two lines rather than truncate ([translated.com](https://translated.com/resources/arabic-rtl-market-localization-mistakes), vendor).
- Next to all-caps Latin text, Arabic looks smaller; Apple suggests about 2 pt larger for the Arabic there (a condition, not a global rule). Arabic needs more line height. ([Apple RTL](https://developer.apple.com/design/human-interface-guidelines/right-to-left), [W3C alreq](https://www.w3.org/TR/alreq/)) The UAE government system sets web body text at 16 px or more with line height 1.5 or more, right-aligned, never justified, and 3 weights per page (5 at most) ([UAE typography](https://designsystem.gov.ae/guidelines/typography); web only, its mobile guideline gives no font rules). Pick a font with full Arabic glyph coverage in every weight you use. Saudi Arabia's government design system ([DGA](https://design.dga.gov.sa/guidelines/foundations/typography), v4.0, web-first) sets IBM Plex Sans, four weights, a body size of 16/24 px, line height of 1.5 or more, 44 × 44 px targets and WCAG 2.1 AA; the Saudi national font is for occasion headlines only, never body text. Its layout uses breakpoints at 600, 960 and 1280 px and a 720 px maximum paragraph width ([DGA layout](https://design.dga.gov.sa/guidelines/foundations/layout-and-spacing)). Its long forms use a numbered step indicator on large screens and a radial stepper on mobile ([DGA form page](https://design.dga.gov.sa/guidelines/templates/form-page)). It has no written rules on RTL mirroring, digits, Hijri dates or tone; its mobile guidance is a Figma kit ([DGA mobile](https://design.dga.gov.sa/designing-for-mobile)).
- No letter-spacing on Arabic, and no stretching with kashida for justification. ([W3C alreq](https://www.w3.org/TR/alreq/)) Emphasise with weight, not italics. Fade or dim a whole word, never glyph by glyph, or the joins show; leave vertical room for diacritics ([WWDC22 Design for Arabic](https://developer.apple.com/videos/play/wwdc2022/10034/); **unverified**, from a summary).
- A paragraph of three or more lines aligns to its own language, not the interface direction; every item in a list aligns the same way, even items in another script ([Apple RTL](https://developer.apple.com/design/human-interface-guidelines/right-to-left)).
- Search: normalise alef forms, yeh and dotless yeh, teh marbuta and heh, tatweel and diacritics, and treat both digit sets as equal (as Lucene's ArabicNormalizer does). See `ia-and-navigation.md` section 5.

## 7. Bidi edge cases

- Flip back, next, sliders and progress; don't flip logos, checkmarks, clocks or photos. ([Apple RTL](https://developer.apple.com/design/human-interface-guidelines/right-to-left))
- Web: set `dir` on `<html>` (CSS and `lang` don't set direction); use `dir="auto"` on user-input fields and `<bdi>` around inserted names and numbers. ([W3C](https://www.w3.org/International/questions/qa-html-dir))
- Phone numbers, emails and URLs render as LTR runs inside Arabic text; text starting with a digit or `+` is the common failure. Android: `BidiFormatter.unicodeWrap()`. ([Android](https://developer.android.com/training/basics/supporting-devices/languages), [W3C bidi](https://www.w3.org/International/articles/inline-bidi-markup/uba-basics))
- The text cursor in an input field must follow the direction of what's being typed; it commonly breaks when a number or emoji sits inside Arabic text. Test it on both platforms ([Abdallah 2020](https://uxdesign.cc/testing-and-designing-for-arabic-speaking-users-acbe701b9fed)).
- Mobile header: the UAE government mobile guideline gives an explicit Arabic order (avatar, notifications, title, back) rather than a mirror of English, and contradicts itself on where the avatar goes ([UAE mobile](https://designsystem.gov.ae/guidelines/mobile-applications)). Follow the platform's mirrored header (`platform.md`) unless you're building for UAE government.
- Trailing punctuation after an English term or number can jump to the wrong side; check every string that ends with one.
- Charts: sources don't settle whether a time axis flips (`accessibility.md` section 6 says it doesn't). Pick one rule per product, record it as a decision, and use it everywhere.

## 8. Culture and family

- Imagery fits regional norms: clothing, gestures (thumbs-up), family size and privacy at home. ([translated.com](https://translated.com/resources/arabic-rtl-market-localization-mistakes), vendor)
- Arabic grammar is gendered: "you" differs for a boy, a girl, and a group. Copy addressed to a child or parent uses the right form from the profile, or a neutral phrasing; never default to masculine for everyone. Plurals and gender go through the i18n library (`content.md` section 3).
- Families can include grandparents and other relatives; don't hard-code "mom and dad".
- **Unverified, no source**: children's privacy norms, household roles, and religious sensitivities in habit categories. Get native review and test with families in each market.

## 9. Not yet covered

- Primary sources for VAT rates, Google Play tax-inclusive countries, Egypt and UAE address formats, InstaPay and Meeza checkout.
- Arabic font recommendations and line-height values.
- Arabizi (Latin-script Arabic) search.
- Regional UX research (all market claims here are from vendors, standards bodies or single practitioner articles).
- The DGA design system's component pages beyond forms (buttons, color, notifications, modals, loading); design.dga.gov.sa loads only from a Saudi IP (Scrapfly `country=sa`).
- The UAE Arabic typography page, a checked transcript of WWDC22 "Design for Arabic" (it doesn't cover Dynamic Type), and Android Arabic font behaviour.
- Arabic-language sources searched 2026-11 had no mobile or Arabic-specific rules: Edraak's free course has no RTL module, Hsoub's design articles are general (one recommends 2:1 contrast; ignore it, WCAG needs 4.5:1), and no Gulf or Egyptian company has published an Arabic UX writing guide. Rwaq, Maharah, Satr and Doroob had nothing relevant.
- Arabic UX writing for children and parents: no published source; the working rules are in the `arabic-ux-writing` skill.
