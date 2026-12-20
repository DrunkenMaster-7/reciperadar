# RecipeRadar

A recipe finder built for SkillMe's Flutter internship, Week 1. The brief asked for a Flutter app that pulls recipes from a free API and shows them in cards and a detail screen. I used that as a starting point and designed it properly instead of just wiring up a list.

I come from a UI/UX design background, not a coding one, so I treated this like a design project first: who is this for, what should they feel, what should they notice first. The coding came after that was decided.

## The idea

A food app's home screen is usually a search bar and a grid. I wanted the app to notice something about you before you ask it anything: what time it is, and roughly where you are.

So the home screen is a solar system. A Sun or a Moon sits in the middle depending on the time of day, and tapping it switches between a day menu and a night menu, each with its own ranking of what fits that moment best (breakfast and dessert rank first in the morning, chicken and meat in the evening, dessert again late at night). Around it, each cuisine or category is a planet. The closest planets are the best fit for right now, so distance from the sun is the hierarchy, not a label.

Two switches let you change how you're looking at it: cuisines or categories as the planets, and all / veg / non-veg as a filter. Below the system, every dish is still there in a plain grid, for anyone who'd rather scan than explore.

There's no fake personalisation here. The only signals used are the clock, your phone's locale (for a home cuisine), and your own veg/non-veg choice. If I don't have real data for something (nutrition, for instance), I left it out rather than making it up.

## What it's built with

- **Flutter**, running as a web app for this submission (`flutter run -d chrome`)
- **TheMealDB** category and ingredient structure as the data shape — the 22 sample dishes are written by hand with real photos, not fetched live, since Week 1 only asked for hardcoded data
- **audioplayers** for a few short sounds (tap, toggle, open, back), generated in Python with a simple plucked-string synth (`tools/make_sounds.py`) rather than downloaded clips
- **Fraunces** and **IBM Plex Mono**, both open-licence fonts, cut down to the exact weights used

Everything visual — the sun, the moon, the planets, the little pot and ladle icons — is drawn in code with `CustomPainter`, not images. That keeps the app light and sharp at any size.

## Screens

| | |
|---|---|
| ![Laptop, day](docs/screenshots/laptop_day.png) | ![Laptop, night](docs/screenshots/laptop_night.png) |
| ![Phone](docs/screenshots/phone_night.png) | ![Recipe detail](docs/screenshots/recipe_detail.png) |

## Running it

```
flutter pub get
flutter run -d chrome
```

Flutter 3.35+ (Dart 3.10+) is needed for the newer language syntax used here.

## Folder map

```
lib/
  models/      Recipe, Diet, FoodGroup, MealTime, Planet — all the logic,
               no UI. This is where "what counts as evening food" lives.
  data/        The 22 sample recipes.
  theme/       Colours, type, spacing — one source of truth for the look.
  services/    Sound + haptic cues.
  widgets/
    common/    Shared pieces: buttons, the menu card frame, illustrations.
    recipe/    The recipe card and grid.
    detail/    Pieces of the recipe detail screen.
    solar/     The sun/moon and the planets.
  screens/     Home, inside a planet, and the recipe detail screen.
test/          Unit tests for the diet detection and ranking logic.
tools/         make_sounds.py — regenerates the four .wav files.
```

## Week 1 brief, and what's extra

Week 1 asked for: a `Recipe` model, hardcoded sample data, a grid of cards, a detail screen, and (as a stretch goal) a responsive column count. All of that is here — `lib/models/recipe.dart`, `lib/data/sample_recipes.dart`, `lib/widgets/recipe/`, `lib/screens/recipe_detail_screen.dart`, and the grid resizes from 2 columns on a phone up to 4 on a laptop.

The solar system, the day/night ranking, the sounds and the illustrations go beyond that brief. I kept going because once I'd decided the app should feel personal rather than generic, a plain grid alone didn't carry that through, so I built the home screen to match.

## Credits

Recipe structure and categories based on [TheMealDB](https://www.themealdb.com/). Fonts: [Fraunces](https://github.com/undercasetype/Fraunces) and [IBM Plex Mono](https://github.com/IBM/plex), both OFL-licensed.
