# Real South Florida (VISE Edition)

![Real South Florida Banner](docs/banner.jpg)

**Crash-free, full-length real Miami & South Florida place, neighborhood, county, key, and venue names for GTA VI (1.0.2.1).**

Part of the **Real Miami Suite**:
- **Real-South-Florida** *(this repo — crash-free map & HUD place names + custom Miami map blips)*
- [Real-Miami-Signage](https://github.com/ZBGC/Real-Miami-Signage) *(1,879 real road signs, real storefronts, gas stations and banks, 197 police and civic car decals, billboards and Florida plates)*
- [Real-Apps-VI](https://github.com/ZBGC/Real-Apps-VI) *(100% in-game phone home screen: 18 real apps, in-app branding & Miami wallpapers)*
- [Real-Brands-VI](https://github.com/ZBGC/Real-Brands-VI) *(crash-free real car makes, 46 models, 82 3D badges, ammo boxes & Miami sports jerseys)*
- [Real-Florida-Overhaul](https://github.com/ZBGC/Real-Florida-Overhaul) *(All-in-One installer bundling all 4 mods)*

![Real map pins](docs/preview_v160_pins.png)


---

## The Wharf, Fort Lauderdale (The Big W on the map)

![The Wharf](docs/big_w_banner.jpg)

A waterfront bar modeled on The Wharf Fort Lauderdale, on the New River by Las Olas. Walk through the entrance arch onto a raised dock with a green lawn, a blue tile bar under a striped awning, navy umbrellas, four food trucks, cornhole, giant Jenga and ping-pong. The signs say **THE WHARF**; the map pin says **The Big W**.

- **Jaden** runs the bar.
- **Big Ben**, a big fluffy white dog, lives on the lawn. Give him a Bluey and your focus meter goes up by 35%. The game has no Komondor, so its fluffiest dog plays him.
- **The Bluey** is a tall blue Long Island Iced Tea that you hold in your hand: **Q** to drink, **G** to throw, **X** to put it down. On a controller, LB drinks and RB throws.

![From the waterfront](docs/big_w_day.png)
![The bar](docs/big_w_bar.png)
![After dark](docs/big_w_night.png)

*These pictures are layout renders made from the mod's own positions and models, not in-game screenshots.*

### The menu
Walk up to the bar or the food truck row and press the key shown on screen. Everything gives back health.

| | |
|---|---|
| **Bluey** | the signature drink, a bright blue Long Island Iced Tea |
| Las Olas Mojito | rum, lime, mint |
| Wharf Rum Punch | dark rum, pineapple |
| Miami Vice Frozen | half colada, half daiquiri |
| Green Cup Special | ask the bartender |
| Birria Tacos | three, with consome |
| Lobster Roll | warm butter, brioche |
| Wood-Fired Pizza | whole pie |
| Mojo Donuts | warm glazed & guava |
| Ice Water | sobers you up |

After about two drinks the camera starts to sway, and it gets stronger with every drink. It wears off by itself. Orders are free; set `Config.charge_money = true` to pay menu prices.

### In the VISE menu, under The Big W
- **Teleport to The Wharf** and **Set GPS**
- **New River (Las Olas)** and **Fort Lauderdale Beach** switch between the two ready-made places
- **Move The Big W Here**, **Rotate left**, **Rotate right**. Your spot is remembered.
- Switches for the bar itself, the bartender and guests, the food trucks and patio music, plus music volume
- **Sober up now**, when you have had a few

More settings, including presets, lights, the tipsy effect, prices and the menu, are in `scripts\lib\big_w_config.luau`.

### Your own music
Put `.wav` files in `scripts\big_w\music\` named `track01.wav`, `track02.wav` and so on, up to 40.

### Good to know
- The bar is built when you come within about 120 m and removed when you leave.
- Hidden game props make the dock floor, steps, bar, food trucks and poles solid.
- If you used v1.7.0 at its default beach spot, the bar moves to the river once. A place you chose yourself stays.
- If a prop or person is missing from your game version, the bar opens without it.

---

## Why This Mod?
Memory-scanning `.asi` name replacers overwrite strings directly in RAM and redirect pointers when a real name is longer than the original (like `Vice Beach` → `Miami Beach` or `Kelly County` → `Collier County`), which can corrupt game string objects and cause `0xC0000005` crashes.

**Real South Florida** uses **VISE 0.9.5's native `vise.gameui.text_override` hook** instead, with its dedicated text store when available:
- **Zero `0xC0000005` crashes** — no raw memory scanning or pointer redirection.
- **Full-length real names** — `Miami Beach`, `Hollywood Beach`, `Miami-Dade County`, `Collier County`, `Fort Lauderdale`, `Little Havana`, `Little Haiti`, `Key Biscayne`, `Coral Gables`, `Coconut Grove`, `Kaseya Center`, `E11EVEN`, `Club Space`, `Hard Rock Stadium`, and more.
- **176 stores, restaurants, banks and gas stations plus 164 places, parks, landmarks and roads / 517 labels**, in 10+ languages.
- **Real logos on the map (new in v1.6.0):** **E11EVEN** and **Club Space** now use the game's own blue pin with the real logo, and **Kaseya Center** and **Hard Rock Stadium** get logo pins of their own. MIA, Jackson Memorial Hospital, the raceways, Naples Police and Miami Firearms icons are included too.
- **No game `.rpf` files modified** — cleanly reverts on unload.
- **Hot-reloadable config** — edit `scripts\lib\real_south_florida_places.luau` in Notepad to customize any name or toggle any category on/off.

---

## Requirements
- GTA VI build **1.0.2.1** (story mode / offline only)
- **VISE 0.9.5 or newer** (`vise_core.dll` + `plugins\vise-luau.asi`; The Big W also uses `plugins\vise-vfs.asi`) on **VODKA**, **larp**, or **VIctory**

---

## Installation
1. Close the game.
2. Extract the release `.zip` anywhere.
3. Double-click **`Install.bat`** (auto-detects VODKA, or prompts for your runner folder).
   - *By hand:* copy the contents of `bin\` into your VISE folder, keeping the folder names.
4. If you previously used `RealPlaces_BySFXenzo.asi`, disable or remove it from `mods\` so both mods don't compete.
5. Launch GTA VI. `vise.log` shows `[RealSouthFlorida] v1.9.0 loaded` with 517 labels and `[TheBigW] v1.2.0 ready`.

---

## Customization
Open `<runner>\scripts\lib\real_south_florida_places.luau` in any text editor:
- Toggle whole categories under `Config.enabled` (`true` / `false`).
- `Config.enabled.map_store_pois = false` turns off the real store names.
- `Config.e11even_icon = "stacked"` or `"line"` picks the E11EVEN logo layout.
- `Config.logo_pins = false` removes the Kaseya Center and Hard Rock Stadium pins.
- Rename any entry by changing its `name = "..."` value (up to 255 UTF-8 bytes).

---

## Included Locations (106 Places)
| In-Game Name | Real South Florida Name | Category |
|---|---|---|
| Leonida | **Florida** | State, Waters & Parks |
| Leonida Keys | **Florida Keys** | State, Waters & Parks |
| Grassrivers | **Everglades** | State, Waters & Parks |
| Gulf of Leonida | **Gulf of Mexico** | State, Waters & Parks |
| Leonida Bay | **Florida Bay** | State, Waters & Parks |
| Lake Leonida | **Lake Okeechobee** | State, Waters & Parks |
| Leonida Straits | **Straits of Florida** | State, Waters & Parks |
| Mount Kalaga National Park | **Ocala National Forest** | State, Waters & Parks |
| Catalan Bay | **Biscayne Bay** | State, Waters & Parks |
| Vice-Dale County | **Miami-Dade County** | Counties |
| South Vice-Dale County | **South Miami-Dade County** | Counties |
| East Vice-Dale County | **East Miami-Dade County** | Counties |
| West Vice-Dale County | **West Miami-Dade County** | Counties |
| Kelly County | **Collier County** | Counties |
| North Kelly County | **North Collier County** | Counties |
| South Kelly County | **South Collier County** | Counties |
| East Kelly County | **East Collier County** | Counties |
| West Kelly County | **West Collier County** | Counties |
| Leonard County | **Broward County** | Counties |
| North Leonard County | **North Broward County** | Counties |
| South Leonard County | **South Broward County** | Counties |
| Mariana County | **Monroe County** | Counties |
| North Mariana County | **North Monroe County** | Counties |
| Lummox County | **Marion County** | Counties |
| East Lummox County | **East Marion County** | Counties |
| Vice City | **Miami** | Miami (Vice City) & Neighborhoods |
| Downtown | **Brickell** | Miami (Vice City) & Neighborhoods |
| Tequesta | **Brickell** | Miami (Vice City) & Neighborhoods |
| Tequesta Retreat | **Brickell Key** | Miami (Vice City) & Neighborhoods |
| Bayside | **Edgewater** | Miami (Vice City) & Neighborhoods |
| Shoreline | **Bayfront** | Miami (Vice City) & Neighborhoods |
| Decor District | **Design District** | Miami (Vice City) & Neighborhoods |
| Vice Decor District | **Miami Design District** | Miami (Vice City) & Neighborhoods |
| Stockyard | **Wynwood** | Miami (Vice City) & Neighborhoods |
| Crosstown | **Overtown** | Miami (Vice City) & Neighborhoods |
| Rockridge | **Allapattah** | Miami (Vice City) & Neighborhoods |
| Balsero | **Hialeah** | Miami (Vice City) & Neighborhoods |
| Little Cuba | **Little Havana** | Miami (Vice City) & Neighborhoods |
| La Perle | **Little Haiti** | Miami (Vice City) & Neighborhoods |
| Peacock Bay | **Coconut Grove** | Miami (Vice City) & Neighborhoods |
| Peacock Estates | **Coral Gables** | Miami (Vice City) & Neighborhoods |
| Salton | **Doral** | Miami (Vice City) & Neighborhoods |
| Southside | **Liberty City** | Miami (Vice City) & Neighborhoods |
| Port Vice City | **PortMiami** | Miami (Vice City) & Neighborhoods |
| Vice City Airport Village | **Miami Airport Village** | Miami (Vice City) & Neighborhoods |
| Vice Beach | **Miami Beach** | Beaches & Bay Islands |
| Ocean Beach | **South Beach** | Beaches & Bay Islands |
| Washington Beach | **Mid-Beach** | Beaches & Bay Islands |
| Vinewood Beach | **Hollywood Beach** | Beaches & Bay Islands |
| Waning Sands | **Fort Lauderdale** | Beaches & Bay Islands |
| Starfish Island | **Star Island** | Beaches & Bay Islands |
| Rialto Islands | **Venetian Islands** | Beaches & Bay Islands |
| Catalan Key | **Key Biscayne** | Beaches & Bay Islands |
| Catalan Island | **Fisher Island** | Beaches & Bay Islands |
| Gloriana Key | **Virginia Key** | Beaches & Bay Islands |
| Leaf Links | **Indian Creek** | Beaches & Bay Islands |
| Oldby Island | **Palm Island** | Beaches & Bay Islands |
| Washington Island | **Sunset Islands** | Beaches & Bay Islands |
| Salton Memorial Island | **Watson Island** | Beaches & Bay Islands |
| Key Lento | **Key Largo** | Florida Keys & Outer Islands |
| Southwind | **Key West** | Florida Keys & Outer Islands |
| Maroon Key | **Marathon** | Florida Keys & Outer Islands |
| Abismo Key | **Big Pine Key** | Florida Keys & Outer Islands |
| Goose Key | **Boca Chica Key** | Florida Keys & Outer Islands |
| Permit Keys | **Islamorada** | Florida Keys & Outer Islands |
| Bobcat Key | **Duck Key** | Florida Keys & Outer Islands |
| Mile Zero Air Station | **Naval Air Station Key West** | Florida Keys & Outer Islands |
| Draper Island | **Marco Island** | Florida Keys & Outer Islands |
| Sharktooth Island | **Peanut Island** | Florida Keys & Outer Islands |
| Little Hardin Island | **Jupiter Island** | Florida Keys & Outer Islands |
| Port Gellhorn | **Panama City** | Towns & Regional Areas |
| Ambrosia | **Clewiston** | Towns & Regional Areas |
| Hamlet | **Homestead** | Towns & Regional Areas |
| Capri | **Naples** | Towns & Regional Areas |
| Belville | **Ocala** | Towns & Regional Areas |
| Emerald Springs | **Silver Springs** | Towns & Regional Areas |
| Watson Bay | **Everglades City** | Towns & Regional Areas |
| Peregrine Bay | **Turkey Point** | Towns & Regional Areas |
| Wild Hog Point | **Chokoloskee** | Towns & Regional Areas |
| Sahara Arena | **Kaseya Center** | Arenas, Stadiums, Malls & Nightlife |
| NINE1NINE | **E11EVEN** | Arenas, Stadiums, Malls & Nightlife |
| NINE1NINE Bar | **E11EVEN Bar** | Arenas, Stadiums, Malls & Nightlife |
| The Vault | **Club Space** | Arenas, Stadiums, Malls & Nightlife |
| Fleeca Field | **Hard Rock Stadium** | Arenas, Stadiums, Malls & Nightlife |
| Fleeca Field Stadium | **Hard Rock Stadium** | Arenas, Stadiums, Malls & Nightlife |
| V-Rock | **Hard Rock Cafe** | Arenas, Stadiums, Malls & Nightlife |
| Merlin's Palace Casino | **Magic City Casino** | Arenas, Stadiums, Malls & Nightlife |
| Vice City Oceanarium | **Miami Seaquarium** | Arenas, Stadiums, Malls & Nightlife |
| Evergreen Mall | **Sawgrass Mills** | Arenas, Stadiums, Malls & Nightlife |
| Galaxy Mall | **Aventura Mall** | Arenas, Stadiums, Malls & Nightlife |
| Vice Museum | **The Bass** | Arenas, Stadiums, Malls & Nightlife |
| VCIA | **MIA** | Miami International Airport |
| VCIA Gator Parking | **MIA Dolphin Garage** | Miami International Airport |
| VCIA Manatee Parking | **MIA Flamingo Garage** | Miami International Airport |
| VCIA Central / N. Terminal / Concourses | **MIA Terminals & Concourses** | Miami International Airport |
| I-97 / I-297 / I-404 | **I-95 / I-395 / I-195** | Highways & Expressways |
| Sunbelt Hwy / Mariner's Hwy | **Florida's Turnpike / Overseas Hwy (US-1)** | Highways & Expressways |
| US-628 / Southside Fwy / Flamingo Pkwy | **Palmetto Expy (SR 826) / Dolphin Expy (SR 836) / Airport Expy (SR 112)** | Highways & Expressways |
| MacAlister / Atlantic / Catalan / Rialto | **MacArthur / Julia Tuttle / Rickenbacker / Venetian Causeways** | Causeways & Bridges |
| Keylime Causeway / Port VC / Tequesta / Evergreen Bridge | **Seven Mile Bridge / PortMiami / Brickell Ave / Sawgrass Mills Bridges** | Causeways & Bridges |
| Ocean Beach / Ocean Sound / Washburn | **Ocean Drive / Collins Ave / Washington Ave** | Miami Streets |
| Catalan Blvd / Del Rio Blvd / SW 8th St | **Biscayne Blvd / Brickell Ave / Calle Ocho (SW 8th St)** | Miami Streets |
| Shoreline Park / Amphitheater / Market | **Bayfront Park / FPL Solar Amphitheater / Bayside Marketplace** | Parks & Landmarks |
| First Pointe / 1010 Murals / Wildland Zoo | **South Pointe Park / Wynwood Walls / Zoo Miami** | Parks & Landmarks |
| Courtland Park Stadium / Manatees Stadium | **loanDepot park / Hard Rock Stadium** | Stadiums & Raceways |
| Boone Speedway / Ambrosia Raceway Park | **Homestead-Miami Speedway / Sebring International Raceway** | Stadiums & Raceways |
| Future Leonida Art Museum / Vice City Arts Center / Civic Center | **Perez Art Museum Miami / Adrienne Arsht Center / Government Center** | Culture & Civic |
| Vice City Hospital / Abismo Key State Park / Ocean Beach Marina | **Jackson Memorial Hospital / Bahia Honda State Park / Miami Beach Marina** | Hospitals & Parks |
| Vice City Narcos / Manatees / Flamingos | **Miami Heat / Miami Dolphins / Miami Marlins** | Miami Pro Teams |
| North & South Vice Ave / Coral Ave / Seaview Blvd | **North & South Miami Ave / Coral Way (Miracle Mile) / Las Olas Blvd** | Miami Streets |

---

## Uninstall
Double-click **`Uninstall.bat`**. Songs you added to The Big W stay.

## License
MIT ([LICENSE](LICENSE)) for the scripts, sounds and original models. The Big W's model files are built on the game's own file format and contain data from it that belongs to Rockstar Games. Not affiliated with any venue shown; names and logos belong to their owners. Fan-made, non-commercial, for offline single-player use only.
