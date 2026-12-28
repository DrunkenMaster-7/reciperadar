# RecipeRadar

A recipe finder built for SkillMe's Flutter internship (Weeks 1 and 2). The brief asked for a Flutter app that pulls recipes from a free API and shows them in cards and a detail screen. I used that as a starting point and designed it properly instead of just wiring up a list.

I come from a UI/UX design background, not a coding one, so I treated this like a design project first: who is this for, what should they feel, what should they notice first. The coding came after that was decided.

## The idea

A food app's home screen is usually a search bar and a grid. I wanted the app to notice something about you before you ask it anything: what time it is, and roughly where you are.

So the home screen is a solar system. A Sun or a Moon sits in the middle depending on the time of day, and tapping it switches between a day menu and a night menu, each with its own ranking of what fits that moment best (breakfast and dessert rank first in the morning, chicken and meat in the evening, dessert again late at night). Around it, each cuisine or category is a planet. The closest planets are the best fit for right now, so distance from the sun is the hierarchy, not a label.

Two switches let you change how you're looking at it: cuisines or categories as the planets, and all / veg / non-veg as a filter. Below the system, every dish is still there in a plain grid, for anyone who'd rather scan than explore.

There's no fake personalisation here. The only signals used are the clock, your phone's locale (for a home cuisine), and your own veg/non-veg choice. If I don't have real data for something (nutrition, for instance), I left it out rather than making it up.

## What it's built with

- **Flutter**, running as a web app for this submission (`flutter run -d chrome`)
- **TheMealDB** category and ingredient structure as the data shape. The 22 sample dishes are written by hand with real photos, not fetched live, since Week 1 only asked for hardcoded data
- **audioplayers** for a few short sounds (tap, toggle, open, back), generated in Python with a simple plucked-string synth (`tools/make_sounds.py`) rather than downloaded clips
- **Fraunces** and **IBM Plex Mono**, both open-licence fonts, cut down to the exact weights used

Everything visual (the sun, the moon, the planets, the cooking pot and the little ladle icons) is drawn in code with `CustomPainter`, not images. That keeps the app light and sharp at any size.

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
  models/      Recipe, Diet, FoodGroup, MealTime, Planet, Favourites, CookLog. All the logic,
               no UI. This is where "what counts as evening food" lives.
  data/        The 22 sample recipes.
  theme/       Colours, type, spacing. One source of truth for the look.
  services/    Sound + haptic cues.
  widgets/
    common/    Shared pieces: buttons, the menu card frame, illustrations.
    recipe/    The recipe card and grid.
    detail/    Pieces of the recipe detail screen.
    solar/     The sun/moon and the planets.
    cook/      The cooking pot drawn for Cook mode.
  screens/     AppShell (bottom tabs), Home, Favourites, inside a planet,
               the recipe detail screen and Cook mode.
test/          Unit and widget tests, including layout checks at four screen sizes.
tools/         make_sounds.py regenerates the four .wav files.
               check.sh runs the analyzer and all tests.
```

## Week 1 brief, and what's extra

Week 1 asked for: a `Recipe` model, hardcoded sample data, a grid of cards, a detail screen, and (as a stretch goal) a responsive column count. All of that is here: `lib/models/recipe.dart`, `lib/data/sample_recipes.dart`, `lib/widgets/recipe/`, `lib/screens/recipe_detail_screen.dart`, and the grid resizes from 2 columns on a phone up to 4 on a laptop.

The solar system, the day/night ranking, the sounds and the illustrations go beyond that brief. I kept going because once I'd decided the app should feel personal rather than generic, a plain grid alone didn't carry that through, so I built the home screen to match.

## Week 2: search, favourites and tabs

Week 2 was about state and navigation. I kept working in the same repo and built every item from the brief:

| Brief | Where it is |
|---|---|
| Tapping a card opens its recipe with `Navigator.push`, passing the `Recipe` through the constructor | `lib/screens/home_screen.dart`, `lib/screens/recipe_detail_screen.dart` |
| A search `TextField` at the top of Home that filters as you type with `setState` | `lib/widgets/common/search_field.dart` |
| A friendly "No recipes found" message when nothing matches | `lib/widgets/common/empty_state.dart` |
| A heart `IconButton` on every card and on the recipe page | `lib/widgets/common/favourite_button.dart` |
| A `BottomNavigationBar` with Home and Favourites tabs | `lib/screens/app_shell.dart`, `lib/screens/favourites_screen.dart` |
| The favourites list kept in the parent that holds the bottom bar | `lib/screens/app_shell.dart` |
| Stretch goal: category chips above the grid | `lib/widgets/recipe/group_chips.dart` |

A few decisions I made along the way:

**Searching is its own mode.** When you type, you already know what you want, so the solar system (which is for browsing) steps aside and the matching dishes take its place. When you clear the box, the system comes back. The search box stays in the same place in both modes so the page never jumps while you type. Search also matches cuisine and category, so typing "thai" or "dessert" works.

**Empty screens are never dead ends.** "No recipes found" says what to try instead and gives a button to clear the search. If your veg filter is what's hiding the results, it offers to show all diets.

**The heart uses saffron, not red,** because saffron is the app's one accent colour. Removing a favourite shows an Undo bar so a wrong tap never loses a dish.

**Why the favourites list is an object and not a plain list.** The parent (`AppShell`) owns the favourites, as the brief asks. But the recipe page and the planet pages are opened with `Navigator.push`, so they are separate screens that the parent's `setState` can't rebuild. A heart on the recipe page would show the wrong state. So the parent owns one small `ChangeNotifier`, and every heart listens to it. The comment at the top of `app_shell.dart` explains this.

### Extra: Cook mode

Every recipe page now ends with a "Start cooking" bar. Cook mode walks you through the dish one step at a time:

1. **Gather.** You tap each ingredient as you set it out and it drops into the pot.
2. **Cook.** One step per screen in big type, so you can read it from the stove. If a step mentions a time ("simmer for 30 minutes"), a timer appears. The flame and the steam on the pot grow as you get closer to the end.
3. **Done.** The dish gets a "cooked" stamp. If you leave halfway, the recipe page offers to resume where you stopped.

### Screens

| | |
|---|---|
| ![Home at night](docs/screenshots/week2_home.jpg) | ![Searching for curry](docs/screenshots/week2_search.jpg) |
| ![Recipe saved to favourites](docs/screenshots/week2_recipe_saved.jpg) | ![Favourites tab](docs/screenshots/week2_favourites.jpg) |
| ![Cook mode](docs/screenshots/week2_cook_mode.jpg) | |

### Testing

```
./tools/check.sh
```

This runs `flutter analyze` and all 41 tests. There is a widget test for every Week 2 "done when" item, and layout tests that open every screen at 320, 375, 768 and 1366 pixels wide. Any text that overflows fails the test.

Known limits: favourites and cooking progress reset when the app reloads, and a running timer stops if you leave Cook mode. Saving them is planned for a later week.

## Credits

Recipe structure and categories based on [TheMealDB](https://www.themealdb.com/). Fonts: [Fraunces](https://github.com/undercasetype/Fraunces) and [IBM Plex Mono](https://github.com/IBM/plex), both OFL-licensed.
