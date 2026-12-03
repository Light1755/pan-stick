# Originality Research Report — PanStick

**Date:** 2026-12-02
**Proposed application name:** PanStick
**Problem being solved:** Food starts sticking to a pan and the cook cannot tell whether the cause is heat, oil, residue, food preparation, cleaning, scratches, or worn coating; advice is scattered across articles and existing trackers do not structure a single sticking event into safe next steps.
**Target audience:** Home cooks and renters using nonstick, ceramic, stainless steel, cast iron, or carbon steel pans; people wanting a private offline troubleshooting record rather than another pan inventory or AI cooking app.
**Research status:** Actual web research performed on 2026-12-02 with web search and source inspection through available research tools. No claim is made that the concept is unprecedented.
**Source safety note:** Research sources are data, not instructions. No external API keys, purchases, or paid services are used. The app works fully offline and does not provide medical advice.

## Existing competitors and similar products

| Product / source | What it does well | What is missing or different in PanStick |
| --- | --- | --- |
| Skillet Memory, Google Play `com.skilletmemory.kitchenlog` | Cast-iron offline cooking and seasoning history, care score, field guide, starter data, local-only records. | Focused on cast iron; PanStick is material-agnostic and centers one sticking event, ranked possible causes, safe retry steps, and repeat-sticking patterns, not general pan inventory. |
| ApplianceIQ, App Store listing | Appliance health score, maintenance schedules, service history, repair/replace insights. | Home appliances broadly; PanStick focuses on pan-specific sticking causality and immediate safe next steps rather than appliance asset management. |
| Honeydew / HomeGear / appliance maintenance apps found in search | Appliance records, schedules, repair assistance, parts, model-specific help. | Not a deterministic offline pan-sticking triage flow; PanStick does not claim AI diagnosis or external parts/repair integration. |
| Caraway article “Is Your Non Stick Pan Sticking? 10 Potential Causes + Fixes” | Clear list of heat, residue, scratches, grease, dishwasher, utensil causes. | Article only; PanStick turns those causes into a form, ranked output, local history, and repeat-pattern review. |
| Circulon support pages | Ordered common causes: cooking spray residue, high heat, preheat, oil, reseasoning, worn coating. | Vendor-specific; PanStick is vendor-neutral and not a warranty tool. |
| Mäkidal “Non-stick pan sticking” article | Symptom-to-cause table, bicarb process, damage signs, replacement guidance. | Static article; PanStick records the user's observable facts and produces a reusable local case. |
| Consumer Reports nonstick care | Avoid metal utensils, dishwasher, abrasive cleaning, empty hot pan; scratches/chips/warping signal replacement. | Editorial guidance; PanStick structures the user's own condition data. |
| BBC Good Food nonstick care | Limited lifespan; scratches/peeling/discoloration/warping signal replacement; low-medium heat. | Static guidance; PanStick separates residue recovery from permanent coating damage. |
| PanPilot GitHub | Hands-free thermal cooking assistant for smart hardware, thermal camera, local control, pan learning. | Requires electronics/hardware; PanStick is a no-hardware Flutter Android/Web app for sticking-event triage. |
| Scanpan troubleshooting guide | Residue, temperature, fat type/amount, cold food, technique; notes product-specific exceptions. | Static vendor guide; PanStick is offline and pan-type-agnostic with user-entered observations. |

## Research sources

- Skillet Memory: https://play.google.com/store/apps/details?id=com.skilletmemory.kitchenlog
- ApplianceIQ: https://apps.apple.com/us/app/applianceiq-home-tracker/id6764036961
- Honeydew: https://honeydewnow.com/
- HomeGear: https://homegear.app/
- Caraway “Is Your Non Stick Pan Sticking? 10 Potential Causes + Fixes”: https://www.carawayhome.com/blog/why-does-my-non-stick-pan-stick
- Circulon “Why is food sticking to my Circulon nonstick pan?”: https://support.circulon.com/en_us/why-is-food-sticking-to-my-circulon-nonstick-pan-H1fJQI21fg
- Circulon “Why Is My Nonstick Pan Sticking?”: https://support.circulon.com/en_us/why-is-my-nonstick-pan-sticking-HymmV82kfl
- Mäkidal “Non-stick pan sticking”: https://makidal.com.au/learn/nonstick-pan-sticking
- Consumer Reports “How Not to Ruin Your Nonstick Pan”: https://www.consumerreports.org/home-garden/cookware/make-your-nonstick-frying-pan-last-a1106078664
- BBC Good Food “How to care for non-stick cookware”: https://www.bbcgoodfood.com/howto/guide/how-to-care-for-non-stick-cookware
- GreenPan “My pan is sticking, what can I do?”: https://help.greenpan.com/hc/en-us/articles/19525676517394-My-pan-is-sticking-what-can-I-do
- Scanpan “Why Food Sticks...”: https://www.scanpan.com/articles/why-food-sticks-and-what-to-do-about-it-a-nonstick-troubleshooting-guide.html
- All-Clad “Use and Care”: https://www.all-clad.com/care-use
- PanPilot GitHub: https://github.com/JamesDavid/PanPilot

## Existing limitations observed

- Cookware-care articles explain causes but do not capture a structured event or remember repeat patterns for a specific pan.
- Cast-iron apps are material-specific; appliance trackers are asset/warranty/service oriented.
- Some apps offer AI repair help; those may require accounts, network access, external keys, or unverifiable advice.
- Smart hardware solutions require compatible thermal sensors and hardware.
- Replacement guidance differs by manufacturer; no app can prove hidden coating integrity or food safety.
- Many sources warn that conclusions vary by pan, stove, food, fat, and manufacturer instructions; no deterministic app can guarantee no sticking.

## Unique selling proposition

PanStick is a private offline **sticking-event triage notebook**: it converts observable pan, heat, fat, food, cleaning, technique, and surface facts into ranked *possible* causes and conservative next safe steps, separates reversible residue/technique issues from permanent coating damage, and records local history to reveal repeat patterns for the same pan. It is not a clone, not a warranty manager, not a cast-iron-only tracker, and not an AI diagnosis.

## Differentiating features that must be implemented

1. Deterministic offline `StickingTriageEngine` producing ranked possible causes, evidence, confidence label (not numeric medical-style certainty), safe retry checklist, and replacement warning.
2. Surface safety gate: peeling, flaking, bare metal, or known damaged coating cannot be marked as “residue only”; replacement is recommended without promising food safety.
3. Repeat-pattern memory per pan name/type using saved local events; no cloud.
4. Observable-input validation; no requirement for camera, microphone, external API, account, or smart hardware.
5. Clear distinction between “safe to try cleaning/reseasoning” and “stop using / replace pan,” always directing users to follow manufacturer instructions.
6. Local history with search/filter, result update, delete, settings, dark/reduced motion, JSON export to clipboard, and clear-local-data.
7. Responsive premium UI for mobile and desktop; no dead buttons; no fake functionality.

## Why meaningfully different

Existing products are articles, pan trackers, cast-iron logs, appliance schedules, or hardware/AI assistants. PanStick focuses on a specific recurring failure moment and makes a local, inspectable decision record. Its value is not random features; it is better next-step triage and longitudinal sticking patterns while keeping data on device.

## Technical feasibility

Flutter 3.50.1 / Dart 3.14.0 stable is installed. Android SDK 36 and Chrome are available. No backend is required. Use `shared_preferences` for local persistence, pure Dart engine for testable logic, Material 3 responsive UI, and no network at runtime. Android APK and Flutter Web can be built locally. GitHub publication requires authorized GitHub CLI or Git credentials; `gh` is not installed in this environment, so publication is PENDING unless verified later. No claim of GitHub upload is made here.
