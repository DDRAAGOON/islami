# Islami

A Flutter app for the Quran, hadith, tasbih, live Quran radio and daily prayer times, built to the Route Academy **Islami** design in Figma.

<p align="center">
  <img src="assets/images/islami_logo.png" width="240" alt="Islami" />
</p>

## Screens

| Screen | What it does |
| --- | --- |
| Splash | Logo, then the intro on a first launch |
| Intro | Five pages, shown once per device, remembered with `shared_preferences` |
| Quran | Search by sura name, a "Most Recently" row, the full sura list, and sura details with recitation audio |
| Ahadeth | Hadith cards read from `assets/files/ahadeth.txt`; tap a card for the full text |
| Sebha | Tasbih counter with the bead ring |
| Radio | Quran radio stations and reciters, streamed from mp3quran.net |
| Time | Prayer times for a chosen city, the next prayer countdown, and the four azkar sets |
| Azkar details | Zekr cards with repeat counts and the source of each zekr |

## Live data

Nothing is baked in. The app calls these when a screen needs them:

| What | API |
| --- | --- |
| Prayer times | `https://api.aladhan.com/v1/timingsByCity` (method 5, Egyptian General Authority) |
| Quran radio stations | `https://mp3quran.net/api/v3/radios?language=ar` |
| Reciters and their servers | `https://www.mp3quran.net/api/v3/reciters?language=ar` |
| Sura recitation audio | the reciter server returned by the API, streamed with `just_audio` |
| Azkar | `https://www.hisnmuslim.com/api/ar/<chapterId>.json` (index: `husn_ar.json`) |

Every networked screen has a loading state, an error state with a retry button, and no silent failures. The last good prayer-times response and the last good azkar chapter are cached on the device, so the Time tab and the azkar screens still open without a connection and say when the shown data was fetched.

The city and country used for prayer times are not hardcoded. Tap the city line on the Time tab to change them, and the choice is saved for next time.

## Where the azkar come from

No azkar text is stored in the repo. Each of the four cards on the Time tab reads one chapter from Hisn Almuslim's public JSON API, which serves `Access-Control-Allow-Origin: *` so the web build calls it directly:

| Card | Chapter |
| --- | --- |
| Morning Azkar | 27, أذكار الصباح والمساء |
| Evening Azkar | 27, أذكار الصباح والمساء |
| Sleeping Azkar | 28, أذكار النوم |
| Waking Azkar | 1, أذكار الاستيقاظ من النوم |

Hisn Almuslim keeps the morning and evening adhkar in one chapter, so both of those cards open chapter 27, and the details screen shows the chapter's own Arabic title as the API returns it. The card-to-chapter mapping lives in one place, `AzkarCategory` in `lib/model/azkar_model.dart`, so pointing a card at different content is a one-line change there.

## Project layout

```
lib/
  data/        prayer times API, mp3quran API, azkar API, device prefs
  model/       sura, prayer times, radio/reciter, zekr models
  ui/screans/  splash, intro, home (five tabs), sura details, hadeth details, azkar details
  ui/utils/    assets, colors, text styles, constants (sura list)
```

## Run it

```bash
flutter pub get
flutter run
```

Web build:

```bash
flutter build web --release
```

## Checks

```bash
flutter analyze   # no errors or warnings, only SDK deprecation infos
flutter test      # 18 tests
```

## Credit

- Design: the Islami UI kit by Route Academy, [Figma file](https://www.figma.com/design/rYIdiZRmbIhvvoGbLPQ9Al/Islami)
- Supervised by **Mohamed Nabil**
- Quran audio, radio stations and reciter data from [mp3quran.net](https://mp3quran.net)
- Prayer times from [AlAdhan](https://aladhan.com)

## Repositories

- `DDRAAGOON/islami` — the personal copy, public.
- `horuscompany/islami` — the company copy, private.

Both hold the same code. The personal copy is public and the company copy is private on purpose, so do not assume otherwise from one of them.
