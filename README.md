# Almirah

An iPhone app that helps you wear all your clothes, not just the ones at the front of the cupboard.

- **Today** suggests an outfit from your clean clothes, starting with what you haven't worn in a while.
- **Clothes** shows everything you own. Add a photo, a name, a kind and a colour.
- **Laundry** holds what you've worn until you mark it as washed.

Everything stays on the phone. It works offline and needs no account.

## See it running without a Mac

Every push builds the app on one of GitHub's Macs, which is free because this repository is public.

1. Open the **Actions** tab and click the newest run.
2. When it finishes, download **screenshots** from the bottom of the page.
3. To tap through the app, download **app-for-appetize**. Unzip it once, then upload the `Almirah-simulator.zip` inside it to [appetize.io](https://appetize.io).

If a run fails, open the red step and read the lines that say `error:`.

## Learn Swift with it on Windows

Install Swift from [swift.org](https://www.swift.org/install/windows/). Then, in this folder:

```
cd Core
swift run TryIt
swift test
```

`TryIt` prints four days of outfits. Read the files in this order:

1. `Core/Sources/AlmirahCore/ClothingItem.swift`: what a piece of clothing is
2. `Core/Sources/AlmirahCore/Stylist.swift`: how an outfit is picked
3. `Core/Sources/AlmirahCore/Wardrobe.swift`: wearing, washing and saving
4. `App/Screens/LaundryScreen.swift`: the simplest screen
5. `App/Screens/TodayScreen.swift`: the main screen

**First exercise:** in `Stylist.swift`, change the `0.6` and `0.4` in `score` to `0.2` and `0.8`. Run `TryIt` again. Which outfits changed, and why?

## How an outfit is picked

Each clean item gets a score. 60% is how long ago you wore it, and 40% is how rarely you wear it. A plain colour with a bright one gets a small bonus. The highest total wins.

## If you get a Mac later

Run `brew install xcodegen`, then `xcodegen generate`, and open `Almirah.xcodeproj`.
