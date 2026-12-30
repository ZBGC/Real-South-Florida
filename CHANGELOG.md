# Changelog

## [1.11.7] - 2026-12-30
- **Installer in Chinese:** the installer window has a language menu now (English and Simplified Chinese). Made by [Coalmeow](https://github.com/Coalmeow), thank you!

## [1.11.6] - 2026-12-29
- **The installer** tells you when your VISE is older than 1.2.1.

## [1.11.5] - 2026-12-28
- **The installer** tells you when your VISE is older than 1.1.0, which can leave far buildings black and signs white, and when your launcher also has a Native version, where VISE cannot load signs, badges and pictures yet.

## [1.11.4] - 2026-12-27
- **The installer** tells you when LARP 0.9 cannot see VISE, and when the launcher is on drive G:, where car badges, signs and shoes cannot load.

## [1.11.3] - 2026-12-26
- **Synced v3.2.0 Release Alignment:** updated script version headers, `vise.mod.json`, and `Install.bat` to `1.11.3`.

## [1.11.2] - 2026-12-26
- **Synced v3.1.0 Release Alignment:** updated script version headers, `vise.mod.json`, and `Install.bat` to `1.11.2`.

## [1.11.1] - 2026-12-26
- **Synced Script Headers & Persistent User Config:** updated header comments and `VERSION` strings to `1.11.1`, added optional `scripts/lib/user_real_south_florida.luau` override loading (preserved across updates), and refreshed `Install.bat`.

## [1.11.0] - 2026-12-26
- **VISE v1.0.0 ready:** updated installer to set `text_label_max_overrides = 4096` and `text_label_store_kib = 2048` in `vise.ini`, added schema-valid `vise.mod.json` (`vise.mod.v1`) for VISE Manager installs, and synced version metadata with Real Florida Overhaul v3.0.0.

## [1.10.6] - 2026-12-25
- **Real Miami gyms on the map:** renamed GTA VI's gyms, memberships, cafes, and social handles to **Equinox**, **Crunch Fitness** (`@CrunchGym`), **Planet Fitness** (`@PlanetFitness`), and **YouFit**.
- **Native menu & placement polish:** improved interaction menu handling, placement alignment, and installer metadata for Real Florida Overhaul v2.9.7.

## [1.10.5] - 2026-12-25
- **Interaction & placement fixes:** improved prompt responsiveness on keyboard and controller, tightened custom prop loading and placement handling, and refreshed installer metadata for Real Florida Overhaul v2.9.6.

## [1.10.4] - 2026-12-24
- **New installer.** It finds Tequila as well as VODKA, and the folder it is started from.

## [1.10.3] - 2026-12-24
- **Fix: missing names with VISE 0.9.9.** That version counts the clothing names of Real Brands VI twice, so 228 names found no place. Both mods now share the lists so that all names fit.
- **Sedano's** on the map in Miami Beach.
- **New installer:** one window with Install, Update and Uninstall.
- Fixes and small improvements.

## [1.10.2] - 2026-12-23
- **Fix:** some parts of the scenery along the coast vanished when the camera was close to them.
- Fixes and small improvements, and the installer prepares the pictures so they show on the first start.

## [1.10.1] - 2026-12-23
- **Real city logos:** when you enter a district, the art now shows the real place. All 48 are redrawn, 24 with the official seal, logo or badge: Homestead, Hialeah, Doral, Fort Lauderdale, Key West, Naples, Miami-Dade, Everglades and more. They show the first time you enter; with rubidadium's [Show Me The Logos](https://github.com/rubidadium/show-me-the-logos) they show every time.
- Bank and gas names on the map match the real signs: Fleeca is TD Bank, ShoreFront is Truist, Druthers is Regions, Xero is Exxon, RON is Shell and Globe Oil is Gulf.
- Six more places have their real names: Medley, Pahokee, Apalachicola, Big Cypress, Fisher Island and Hibiscus Island.
- Bank names on the map match the real signs: Lombank is Citibank and Maze Bank is Santander.
- The passenger railroad is called Brightline.
- Fixes and small improvements.

## [1.10.0] - 2026-12-22
- Store names on the map match the real signs: Eris is Nike, Marbles is Checkers, Nola is H&M, Alpha Sports is Champs Sports and Slinger is Levi's.
- Fixes and small improvements.

## [1.9.0] - 2026-12-22
- Gas station names on the map now match their signs: Xero is Shell, Globe Oil is Chevron and Arrow is Mobil.

## [1.8.0] - 2026-12-22
- **176 real stores on the map:** Taco Bell, 7-Eleven, Pollo Tropical, Burger King, Publix, Starbucks, Chase, Bank of America, Wells Fargo, Chevron, Shell, Wawa and more, for 517 labels in total.

## [1.7.0] - 2026-12-22
- Fixes and small improvements, including a crash fix.

## [1.6.0] - 2026-12-22
- **E11EVEN and Club Space map icons rebuilt** on the game's own blue nightlife pin, with the real logos. Earlier versions left the game's icons showing on the pause map.
- **New logo pins** for Kaseya Center and Hard Rock Stadium (`Config.logo_pins`).
- `Config.e11even_icon` chooses a stacked or one-line E11EVEN logo.
- The installer and uninstaller handle the new icon folder.

## [1.5.0] - 2026-12-22
- **Auto 10-Language Localization (`LOCALIZATION::GET_CURRENT_LANGUAGE`):**
  - Automatically detects GTA VI's active language at startup (**English, French, Spanish, German, Portuguese, Italian, Polish, Russian, Japanese, Korean, Simplified Chinese, Traditional Chinese**) via `scripts/lib/real_south_florida_i18n.luau`.
  - Translates geographic names (counties, keys, bays, waters, parks, bridges, terminals & major districts like *Comté de Miami-Dade*, *Cayos de Florida*, *マイアミ・デイド郡*) while keeping iconic Miami proper landmarks (*Brickell, Wynwood, Kaseya Center, E11EVEN, Club Space*) crisp!
  - Set `Config.language = "auto"` (default) or manually override (`"en"`, `"fr"`, `"es"`, `"ja"`, etc.) in `scripts/lib/real_south_florida_places.luau`.

## v1.4.0
- **Zero-Overflow Dual-Store Architecture + Native `.dgtex` Map Blips (`0` `gameui.text_override` slots, `0` `picture_bind` slots!):**
  - Switched text overrides to VISE 0.9.5's dedicated **`VISE::_SET_TEXT_LABEL`** store (with automatic seamless fallback to `vise.gameui.text_override`). `Install.ps1` now automatically sets `text_label_max_overrides = 1024` and `text_label_store_kib = 1024` in `vise.ini` — freeing **100%** of the shared 512-slot `vise.gameui.text_override` pool for other mods (`Homestead`, `ExtendedShops`, `VICEHUSTLING`, `bhm`, `Leonida Exchange`)!
  - Enabled **`extra_streets = true`** by default — now **164 places, parks, landmarks, streets & highways / 312 verified labels** active out of the box!
  - Converted all **10 custom Miami map & radar blips** (*E11EVEN, Club Space, MIA, Kaseya Center, Hard Rock Stadium, Jackson Memorial Hospital, Homestead-Miami/Sebring Speedway, Naples PD, Miami Firearms*) from `picture_bind` to native **`.dgtex`** overrides in `mods\textures\real-south-florida\blips\` (eliminates VISE's 16-slot `picture_bind` `out_of_memory` limit completely + fixes 1-digit hex typo on Jackson Memorial blip `0x194D8B629DC211FA`!).

## v1.3.0
- **NEW 10 Custom Real-World Map & Radar Blips (`Config.custom_blips = true` — 0 VISE text slots!):**
  - Bound live via VISE 0.9.5's `vise.gameui.picture_bind` (zero `.rpf` edits, cleanly unbinds on unload):
    - **E11EVEN Miami** *(neon pink/cyan `11` replacing NineNine Club)*
    - **Club Space** *(signature crescent/star `SPACE` emblem replacing The Vault's `V`)*
    - **MIA (Miami International Airport)** *(clean airport blip)*
    - **Kaseya Center / Miami Heat** *(arena flame/basketball blip)*
    - **Hard Rock Stadium** *(teal & orange stadium blip)*
    - **Jackson Memorial Hospital** *(blue/white medical crest)*
    - **Homestead-Miami / Sebring Speedway** *(checkered raceway blip)*
    - **Naples Police** & **Miami Firearms** contact/store avatars
- Updated `Install.ps1` / `Uninstall.ps1` to install and remove `scripts\real_south_florida_blips\`.

## v1.2.0
- Added **20 Iconic Miami POIs, Parks, Museums, Hospitals, Raceways & Pro Teams** (`parks_and_landmarks = true` — now **154 locations & roads / 302 verified crash-free hashes**):
  - **Parks & Waterfront:** `Shoreline Park → Bayfront Park`, `Shoreline Park Amphitheater → FPL Solar Amphitheater`, `Shoreline Market → Bayside Marketplace`, `First Pointe → South Pointe Park`, `1010 Murals → Wynwood Walls`, `Abismo Key State Park → Bahia Honda State Park`, `Ocean Beach Marina → Miami Beach Marina`
  - **Stadiums, Raceways & Teams:** `Courtland Park Stadium → loanDepot park`, `Manatees Stadium → Hard Rock Stadium`, `Boone Speedway → Homestead-Miami Speedway`, `Ambrosia Raceway Park → Sebring International Raceway`, `Vice City Narcos → Miami Heat`, `Vice City Manatees → Miami Dolphins`, `Vice City Flamingos → Miami Marlins`
  - **Culture, Civic & Hospitals:** `Future Leonida Art Museum → Perez Art Museum Miami`, `Vice City Arts Center → Adrienne Arsht Center`, `Vice Civic Center → Government Center`, `Wildland Zoo → Zoo Miami`, `Vice City Hospital → Jackson Memorial Hospital`

## v1.1.0
- Added **28 Iconic Real Miami Streets, Causeways & Highways** (`streets_and_highways = true` — now **134 locations & roads / 254 verified hashes**, safely fitting alongside the entire Real Miami Suite under VISE's 512 global slot cap!):
  - **Highways & Expressways:** `I-95`, `I-395`, `I-195`, `Florida's Turnpike`, `Overseas Hwy (US-1)`, `Palmetto Expy (SR 826)`, `Dolphin Expy (SR 836)`, `Julia Tuttle Fwy (I-195)`, `South Dixie Hwy (US-1)`, `Airport Expy (SR 112)`
  - **Causeways & Bridges:** `MacArthur Causeway`, `Julia Tuttle Causeway`, `Rickenbacker Causeway`, `Venetian Causeway`, `PortMiami Bridge`, `Brickell Avenue Bridge`, `Sawgrass Mills Bridge`, `Seven Mile Bridge`
  - **Streets & Boulevards:** `Ocean Drive`, `Collins Avenue`, `Washington Avenue`, `Biscayne Boulevard`, `Brickell Avenue`, `Calle Ocho (SW 8th St)`, `North Miami Avenue`, `South Miami Avenue`, `Coral Way (Miracle Mile)`, `Las Olas Boulevard`
- Added optional `extra_streets = false` toggle (10 additional roads & Keys bridges: `Alton Road`, `Flagler Street`, `Bayshore Drive`, `Brickell Bay Drive`, `Star Island Drive`, `Gratigny Pkwy`, `Jewfish Creek Bridge`, `Channel Two Bridge`, `Jolley Bridge`, `NW 36th St`).

## v1.0.2
- Fixed mall mapping accuracy: **Evergreen Mall → Sawgrass Mills** (Sunrise / Broward) and **Galaxy Mall → Aventura Mall**.

## v1.0.1
- Added **VCIA → MIA** (all 3 overview map / UI hashes) plus 14 airport terminal, concourse, and real MIA garage labels (`MIA Central`, `MIA Terminal`, `MIA Dolphin Garage`, `MIA Flamingo Garage`, etc.) — now **106 places / 226 verified hashes**.

## v1.0.0
- Initial release: 91 South Florida places & venues across 206 verified GTA VI 1.0.2.1 English text label hashes via VISE 0.9.5 `vise.gameui.text_override`.
- Modular toggleable categories and user-editable config in `scripts/lib/real_south_florida_places.luau`.
- Automatic VODKA/VISE installer and uninstaller.
