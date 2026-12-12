<div align="center">

<img src=".github/readme/losat-icon.svg" width="120" alt="Losat icon">

# Losat

A personal, red-and-black spin-off of Mangayomi for reading manga and novels and watching anime.

</div>

## Status

Early work in progress. Windows comes first; other platforms will follow once the base is solid.

| Branch | What it holds |
| --- | --- |
| `main` | The fork as it was (Mangayomi 0.9.2) |
| `sync-0.9.97` | The final upstream Mangayomi code (0.9.97 plus its last fixes) |
| `losat-rename` | Active work: the Losat rename on top of 0.9.97 |

Planned, in order:

1. Get the renamed app building on Windows
2. New app icon
3. Red and black theme
4. Sidebar navigation in place of the bottom bar, with a reworked library screen

## Credits

Losat is built on [Mangayomi](https://github.com/kodjodevf/mangayomi) by Moustapha Kodjo Amadou and the Mangayomi contributors. The reader, player, extension system, trackers, sync and everything else that makes the app work is their work. Losat changes the name, the look and the layout.

Mangayomi is licensed under the Apache License 2.0, and so is Losat. See [`LICENSE`](LICENSE).

## Building on Windows

You need Git, Visual Studio 2022 with the "Desktop development with C++" workload, the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable) and the [Rust toolchain](https://www.rust-lang.org/tools/install) (stable). Windows Developer Mode must be on.

```powershell
git clone -b losat-rename https://github.com/Somekidlol/Losat.git
cd Losat
flutter doctor
flutter pub get
flutter run -d windows
```

## Disclaimer

Losat does not host or include any content. Sources come from extensions that users add themselves, and the developers of this app have no affiliation with the content providers those extensions reach.
