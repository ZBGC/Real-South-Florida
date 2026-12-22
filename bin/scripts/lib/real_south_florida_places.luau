-- Real South Florida v1.5.0 - Place, Park, Landmark, Street & Highway Configuration
-- Edit any replacement name below or toggle any category on/off.
-- Save this file while the game runs (or restart) to apply changes.
-- Uses VISE's 1,024-slot VISE::_SET_TEXT_LABEL store (with automatic gameui.text_override fallback)
-- and native .dgtex custom map blips in mods\textures\real-south-florida\blips\ (0 picture_bind slots!).
-- Supports Auto 10-Language Localization via LOCALIZATION::GET_CURRENT_LANGUAGE (EN/FR/ES/DE/PT/IT/PL/RU/JA/KO/ZH).

local Config = {}

Config.language = "auto"    -- "auto" detects GTA VI's active language, or force "en", "fr", "es", "de", "pt", "it", "pl", "ru", "ja", "ko", "zh", "zh-tw"
Config.custom_blips = true  -- Set false to keep stock GTA VI map/radar blip icons (0 text slots used!)

-- Custom Real-World Miami Map & Radar Blip Icons (verified ttdb_ui.ttpf 64x64 / 128x128 keys)
Config.blips = {
    { asset_key = "0x29911DB0E75C2333", file = "real_south_florida_blips/blip_e11even.png",          name = "rsf_blip_e11even" },          -- Strip Club -> E11EVEN (neon 11)
    { asset_key = "0xAEF31DDD9D9639C6", file = "real_south_florida_blips/blip_club_space.png",       name = "rsf_blip_club_space" },       -- Nightlife filter -> Club Space
    { asset_key = "0x79A22C7FF24C625B", file = "real_south_florida_blips/blip_club_space.png",       name = "rsf_blip_club_space_cash" },  -- Nightclub cash -> Club Space
    { asset_key = "0x191CAB4881E5BCEB", file = "real_south_florida_blips/blip_mia.png",              name = "rsf_blip_mia" },              -- Airport plane -> MIA
    { asset_key = "0xB11132EFAF84791B", file = "real_south_florida_blips/blip_kaseya.png",           name = "rsf_blip_kaseya" },           -- Basketball -> Kaseya Center / Heat
    { asset_key = "0xBA4EC26A622B6318", file = "real_south_florida_blips/blip_hardrock.png",         name = "rsf_blip_hardrock" },         -- Sports crest -> Hard Rock Stadium
    { asset_key = "0x194D8B629DC211FA", file = "real_south_florida_blips/blip_jackson.png",          name = "rsf_blip_jackson" },          -- Hospital -> Jackson Memorial
    { asset_key = "0xD4AD3420BC6D35C6", file = "real_south_florida_blips/blip_speedway.png",         name = "rsf_blip_speedway" },         -- Raceway -> Homestead-Miami / Sebring
    { asset_key = "0x0027340E90B8DCFC", file = "real_south_florida_blips/avatar_naples_pd.png",      name = "rsf_avatar_naples_pd" },      -- Capri Police -> Naples Police
    { asset_key = "0x99F967FD76D3C21E", file = "real_south_florida_blips/avatar_miami_firearms.png", name = "rsf_avatar_miami_firearms" }, -- Vice City Firearms -> Miami Firearms
}

Config.enabled = {
    state_and_waters = true,
    counties = true,
    vice_city = true,
    beaches_and_islands = true,
    keys_and_outer_islands = true,
    towns = true,
    venues_and_nightlife = true,
    parks_and_landmarks = true,   -- 20 iconic Miami parks, stadiums, museums, hospitals & raceways (48 hashes)
    streets_and_highways = true,  -- 28 iconic Miami streets, causeways & highways
    extra_streets = true,         -- 10 additional Miami streets & Keys bridges (Alton Rd, Flagler St, Star Island Dr, etc. — 312 total!)
}

-- Each entry: { orig = "In-Game Name", name = "Real Name", hashes = { 0x..., ... } }
Config.categories = {
    -- State, Waters & Parks
    state_and_waters = {
        { orig = "Leonida", name = "Florida", hashes = { 0xF060EDF5 } },
        { orig = "Leonida Keys", name = "Florida Keys", hashes = { 0x1DF6340D } },
        { orig = "Grassrivers", name = "Everglades", hashes = { 0x5CA7E700, 0xF8664824 } },
        { orig = "Gulf of Leonida", name = "Gulf of Mexico", hashes = { 0x0D6A039D } },
        { orig = "Leonida Bay", name = "Florida Bay", hashes = { 0xEC508094 } },
        { orig = "Lake Leonida", name = "Lake Okeechobee", hashes = { 0x5B450705, 0xDA77561D } },
        { orig = "Leonida Straits", name = "Straits of Florida", hashes = { 0x93FAA737 } },
        { orig = "Mount Kalaga National Park", name = "Ocala National Forest", hashes = { 0xA190AD96 } },
        { orig = "Catalan Bay", name = "Biscayne Bay", hashes = { 0x71344FAC } },
    },
    -- Counties
    counties = {
        { orig = "Vice-Dale County", name = "Miami-Dade County", hashes = { 0x3DFEE6FF, 0x8C4C8DB1, 0xD86FCB18 } },
        { orig = "South Vice-Dale County", name = "South Miami-Dade County", hashes = { 0x98D3A2E8 } },
        { orig = "East Vice-Dale County", name = "East Miami-Dade County", hashes = { 0xB74D469B } },
        { orig = "West Vice-Dale County", name = "West Miami-Dade County", hashes = { 0xBB7B97E7 } },
        { orig = "Kelly County", name = "Collier County", hashes = { 0x55429E06, 0x99391236, 0xCA5FA335 } },
        { orig = "North Kelly County", name = "North Collier County", hashes = { 0x19FB7B2F, 0x2508E837, 0xDB3105C7 } },
        { orig = "South Kelly County", name = "South Collier County", hashes = { 0xEE888A3E } },
        { orig = "East Kelly County", name = "East Collier County", hashes = { 0x0309C865, 0xA4014843 } },
        { orig = "West Kelly County", name = "West Collier County", hashes = { 0x065823FA } },
        { orig = "Leonard County", name = "Broward County", hashes = { 0x09B5061C, 0x7AFD4B35, 0xE6D13C57 } },
        { orig = "North Leonard County", name = "North Broward County", hashes = { 0xD2C59FEE } },
        { orig = "South Leonard County", name = "South Broward County", hashes = { 0x911F639D } },
        { orig = "Mariana County", name = "Monroe County", hashes = { 0x34C7479F, 0x4143E40F, 0xF4C2D704 } },
        { orig = "North Mariana County", name = "North Monroe County", hashes = { 0x04DD6BA1 } },
        { orig = "Lummox County", name = "Marion County", hashes = { 0x2DB94E0C, 0x4FB5B74A, 0xB3BD1724 } },
        { orig = "East Lummox County", name = "East Marion County", hashes = { 0xC5D26D93 } },
    },
    -- Miami (Vice City) & Neighborhoods
    vice_city = {
        { orig = "Vice City", name = "Miami", hashes = { 0x2C0DFE83, 0x80F94026, 0xAF389CA4 } },
        { orig = "Downtown", name = "Brickell", hashes = { 0x65440A17, 0x66A2E17C, 0x6C94B885, 0x815EB83C, 0xCB58092B } },
        { orig = "Tequesta", name = "Brickell", hashes = { 0x11332BDF, 0xD621E1B5, 0xDD9856DC } },
        { orig = "Tequesta Retreat", name = "Brickell Key", hashes = { 0xA61A9B22 } },
        { orig = "Bayside", name = "Edgewater", hashes = { 0xECE4EE09 } },
        { orig = "Shoreline", name = "Bayfront", hashes = { 0x1773E809 } },
        { orig = "Decor District", name = "Design District", hashes = { 0x7CF3687B, 0x9C8E58B5, 0xD4142A9E } },
        { orig = "Vice Decor District", name = "Miami Design District", hashes = { 0x419D9E43 } },
        { orig = "Stockyard", name = "Wynwood", hashes = { 0x817EF811, 0xE972D885 } },
        { orig = "Crosstown", name = "Overtown", hashes = { 0x1086567D, 0x38911BD0, 0x6B80BAEB, 0x9F251DD8, 0xFE663F2E } },
        { orig = "Rockridge", name = "Allapattah", hashes = { 0x268E4438 } },
        { orig = "Balsero", name = "Hialeah", hashes = { 0x49B8EF3C, 0xA2813F4F, 0xB12A0A24, 0xC402967D, 0xD8BB47DF } },
        { orig = "Little Cuba", name = "Little Havana", hashes = { 0x9FED6CDE } },
        { orig = "La Perle", name = "Little Haiti", hashes = { 0x2B7C98DD, 0x4996BDDB, 0x5D863FBE } },
        { orig = "Peacock Bay", name = "Coconut Grove", hashes = { 0xA4AE63A1, 0xAC4F8E11, 0xB22DEFA5, 0xC2FCF989 } },
        { orig = "Peacock Estates", name = "Coral Gables", hashes = { 0x09D4250B, 0x3D439093, 0x7556BED5 } },
        { orig = "Salton", name = "Doral", hashes = { 0x4881B612, 0x7003A7D2, 0x97B6D840 } },
        { orig = "Southside", name = "Liberty City", hashes = { 0x317CA4DC, 0x474228CA, 0xEC1ED289 } },
        { orig = "Port Vice City", name = "PortMiami", hashes = { 0x6A0FC78F, 0xF3CD691F } },
        { orig = "Vice City Airport Village", name = "Miami Airport Village", hashes = { 0x55BDC034 } },
    },
    -- Beaches & Bay Islands
    beaches_and_islands = {
        { orig = "Vice Beach", name = "Miami Beach", hashes = { 0x99CB7E2C, 0xA47D6981, 0xA9537B8B } },
        { orig = "Ocean Beach", name = "South Beach", hashes = { 0x2625203A, 0x32367ABD, 0x56B5FE57, 0xAFFB0292, 0xDBECF60C, 0xE3748DC0 } },
        { orig = "Washington Beach", name = "Mid-Beach", hashes = { 0x8CDBAC58, 0xA5D9F343 } },
        { orig = "Vinewood Beach", name = "Hollywood Beach", hashes = { 0x3BFC3502 } },
        { orig = "Waning Sands", name = "Fort Lauderdale", hashes = { 0x0051D4B8, 0x63809753, 0x99240D99, 0xA1A5EF9F, 0xB29A247C, 0xCC14565B } },
        { orig = "Starfish Island", name = "Star Island", hashes = { 0x11BC6333, 0x44C0906A, 0xE233D476 } },
        { orig = "Rialto Islands", name = "Venetian Islands", hashes = { 0xF6637AD6 } },
        { orig = "Catalan Key", name = "Key Biscayne", hashes = { 0x3997008B } },
        { orig = "Catalan Island", name = "Fisher Island", hashes = { 0x8042BE60 } },
        { orig = "Gloriana Key", name = "Virginia Key", hashes = { 0x87DB2458, 0xE313341F } },
        { orig = "Leaf Links", name = "Indian Creek", hashes = { 0x41A831D4, 0x929D2EAD, 0xAF1F2970, 0xDCC321A9, 0xF5EA5D82 } },
        { orig = "Oldby Island", name = "Palm Island", hashes = { 0x236396FC } },
        { orig = "Washington Island", name = "Sunset Islands", hashes = { 0x4E6F9D4E } },
        { orig = "Salton Memorial Island", name = "Watson Island", hashes = { 0x1BA15AEE } },
    },
    -- Florida Keys & Outer Islands
    keys_and_outer_islands = {
        { orig = "Key Lento", name = "Key Largo", hashes = { 0x03ADC58D, 0x1648C4D5, 0x5146E963 } },
        { orig = "Southwind", name = "Key West", hashes = { 0x77E6FFE0 } },
        { orig = "Maroon Key", name = "Marathon", hashes = { 0x5D8B29EC } },
        { orig = "Abismo Key", name = "Big Pine Key", hashes = { 0x96CC4481, 0xEB967610 } },
        { orig = "Goose Key", name = "Boca Chica Key", hashes = { 0xF1808684 } },
        { orig = "Permit Keys", name = "Islamorada", hashes = { 0x5C0A908D } },
        { orig = "Bobcat Key", name = "Duck Key", hashes = { 0xCEAB92E1 } },
        { orig = "Mile Zero Air Station", name = "Naval Air Station Key West", hashes = { 0xA060F298, 0xEF13DB66 } },
        { orig = "Draper Island", name = "Marco Island", hashes = { 0x4CEC5455, 0x5E8F54F3, 0x66299572, 0xAA003741, 0xAA333630 } },
        { orig = "Sharktooth Island", name = "Peanut Island", hashes = { 0x5D1CE012 } },
        { orig = "Little Hardin Island", name = "Jupiter Island", hashes = { 0x13583183 } },
    },
    -- Towns & Regional Areas
    towns = {
        { orig = "Port Gellhorn", name = "Panama City", hashes = { 0x2AE55C6A, 0x35D46AB4, 0x3F025B3C, 0x5D0888EF, 0x6862CAF4, 0x9D36AE72, 0xC7827AFD, 0xC81675F3, 0xF4EAAD93, 0xF7D8F9FC } },
        { orig = "Ambrosia", name = "Clewiston", hashes = { 0x36F4173E, 0x5D799480, 0xE5A6D40C, 0xF7B598DD } },
        { orig = "Hamlet", name = "Homestead", hashes = { 0x020FDA11, 0x3449F4D2, 0xA412BAA1, 0xB2B542FE, 0xBE7E3B2F } },
        { orig = "Capri", name = "Naples", hashes = { 0x0112749F, 0x10BB0886, 0x11244008, 0x4EBE5BB1, 0x60E39D50, 0xBCCC4070, 0xD619CDCC } },
        { orig = "Belville", name = "Ocala", hashes = { 0xCDCA5611 } },
        { orig = "Emerald Springs", name = "Silver Springs", hashes = { 0xE791B84C } },
        { orig = "Watson Bay", name = "Everglades City", hashes = { 0x17C1698B, 0x26C1FF34, 0x39F9D444, 0x4D10EA8C, 0xA2D2075C, 0xCAB5885E, 0xDA21C37F } },
        { orig = "Peregrine Bay", name = "Turkey Point", hashes = { 0x38FE9E47 } },
        { orig = "Wild Hog Point", name = "Chokoloskee", hashes = { 0x9FF78274 } },
    },
    -- Arenas, Stadiums, Malls & Nightlife
    venues_and_nightlife = {
        { orig = "Sahara Arena", name = "Kaseya Center", hashes = { 0x3FB96E1A, 0xA5164F77 } },
        { orig = "NINE1NINE", name = "E11EVEN", hashes = { 0x202EDEDF, 0x5FA4AB24, 0xA8A68D7B, 0xC441F232 } },
        { orig = "NINE1NINE Bar", name = "E11EVEN Bar", hashes = { 0x1285EC9D, 0xA03B880A } },
        { orig = "The Vault", name = "Club Space", hashes = { 0x0D3078E8, 0x142B7313, 0x3E16338A, 0x6C6E7C4A } },
        { orig = "Fleeca Field", name = "Hard Rock Stadium", hashes = { 0x69E7CC01 } },
        { orig = "Fleeca Field Stadium", name = "Hard Rock Stadium", hashes = { 0xF9761244 } },
        { orig = "V-Rock", name = "Hard Rock Cafe", hashes = { 0x46BFF9F2, 0xC93A6878 } },
        { orig = "Merlin's Palace Casino", name = "Magic City Casino", hashes = { 0x963D8A1D } },
        { orig = "Vice City Oceanarium", name = "Miami Seaquarium", hashes = { 0x5870B3BB } },
        { orig = "Evergreen Mall", name = "Sawgrass Mills", hashes = { 0x4D30F9F9, 0x605888B4, 0x723DA8E6, 0x831550F4, 0xC43F9324 } },
        { orig = "Galaxy Mall", name = "Aventura Mall", hashes = { 0xB0785836 } },
        { orig = "Vice Museum", name = "The Bass", hashes = { 0x0F7E4AF1 } },
        -- Miami International Airport (VCIA -> MIA)
        { orig = "VCIA", name = "MIA", hashes = { 0x56479F41, 0x6E063C74, 0xB5FE44A2 } },
        { orig = "Vice City Airport Central", name = "MIA Central", hashes = { 0x7617BA32, 0xC21698B4, 0xC32264BB } },
        { orig = "Vice City Airport Terminal", name = "MIA Terminal", hashes = { 0x9576BF79 } },
        { orig = "VCIA Central Terminal", name = "MIA Central Terminal", hashes = { 0x8F034F54 } },
        { orig = "VCIA N. Terminal", name = "MIA N. Terminal", hashes = { 0x00A45B4D } },
        { orig = "VCIA Concourse", name = "MIA Concourse", hashes = { 0x3D401255 } },
        { orig = "VCIA Concourse E", name = "MIA Concourse E", hashes = { 0xCF6175BD } },
        { orig = "VCIA Circular", name = "MIA Circular", hashes = { 0x469ABE40 } },
        { orig = "VCIA Parking South", name = "MIA Parking South", hashes = { 0xB84BDD20 } },
        { orig = "VCIA Gator Parking", name = "MIA Dolphin Garage", hashes = { 0x04F9535B, 0x4D8F5771 } },
        { orig = "VCIA Manatee Parking", name = "MIA Flamingo Garage", hashes = { 0x9D0866DB } },
        { orig = "VCIA Walkway", name = "MIA Walkway", hashes = { 0x5CEE97C5 } },
        { orig = "VCIA Passenger Bridge", name = "MIA Passenger Bridge", hashes = { 0x5ED47321 } },
        { orig = "VCIA North Central Gate", name = "MIA North Central Gate", hashes = { 0x5EC2CD93 } },
        { orig = "VCIA Allied Air Hangar", name = "MIA Allied Air Hangar", hashes = { 0x19FFBEEA } },
    },
    -- Iconic Miami Parks, Museums, Hospitals, Raceways & Pro Teams (20 entries / 48 verified hashes)
    parks_and_landmarks = {
        { orig = "Shoreline Park", name = "Bayfront Park", hashes = { 0x0E99217B, 0x125E7659 } },
        { orig = "Shoreline Park Amphitheater", name = "FPL Solar Amphitheater", hashes = { 0x6CB445EE } },
        { orig = "Shoreline Market", name = "Bayside Marketplace", hashes = { 0x3A83E5C7, 0xB8C2DEB3, 0xC03FD8A4, 0xC4FBB9C1, 0xD90A4A51 } },
        { orig = "First Pointe", name = "South Pointe Park", hashes = { 0x40A51DA5 } },
        { orig = "1010 Murals", name = "Wynwood Walls", hashes = { 0x5C439D25, 0x86A05E17 } },
        { orig = "Courtland Park Stadium", name = "loanDepot park", hashes = { 0x0AA07F43 } },
        { orig = "Manatees Stadium", name = "Hard Rock Stadium", hashes = { 0x68AD1F5D, 0xE5DC6721 } },
        { orig = "Boone Speedway", name = "Homestead-Miami Speedway", hashes = { 0x780A6EB1, 0x951AA763, 0xABB78C4E, 0xD035F0EC } },
        { orig = "Ambrosia Raceway Park", name = "Sebring International Raceway", hashes = { 0x3DF2CEE0, 0x60881609, 0x648DDD9A } },
        { orig = "Ambrosia Raceway", name = "Sebring Raceway", hashes = { 0xCEB6FBB0 } },
        { orig = "Future Leonida Art Museum", name = "Perez Art Museum Miami", hashes = { 0x476B3EA6, 0x6607BCCE, 0x68753752 } },
        { orig = "Vice City Arts Center", name = "Adrienne Arsht Center", hashes = { 0x1EA7F2C0, 0x59090277, 0xA4AAF761 } },
        { orig = "Vice Civic Center", name = "Government Center", hashes = { 0x03353BDB, 0x84A80D87, 0x92F373E9, 0x94617BAB, 0xAFFDC9D0, 0xCCC42320, 0xD10F48F7 } },
        { orig = "Wildland Zoo", name = "Zoo Miami", hashes = { 0x54C91A51, 0x5D45DEA0, 0xB37996BD, 0xDB78A60C } },
        { orig = "Vice City Hospital", name = "Jackson Memorial Hospital", hashes = { 0xBCDA90EC } },
        { orig = "Abismo Key State Park", name = "Bahia Honda State Park", hashes = { 0x8122C3B6 } },
        { orig = "Ocean Beach Marina", name = "Miami Beach Marina", hashes = { 0x61A1FE62 } },
        { orig = "Vice City Narcos", name = "Miami Heat", hashes = { 0x1AE66970, 0xA330D640 } },
        { orig = "Vice City Manatees", name = "Miami Dolphins", hashes = { 0x3D4092F7, 0xDC1C47FA } },
        { orig = "Vice City Flamingos", name = "Miami Marlins", hashes = { 0x9C8B4F48, 0xBB5986A1 } },
    },
    -- Iconic Miami Streets, Causeways & Highways (28 verified global HUD labels)
    streets_and_highways = {
        -- Highways & Expressways
        { orig = "I-97", name = "I-95", hashes = { 0xEEB86544 } },
        { orig = "I-297", name = "I-395", hashes = { 0x07120C82 } },
        { orig = "I-404", name = "I-195", hashes = { 0x64D0D0D6 } },
        { orig = "Sunbelt Hwy", name = "Florida's Turnpike", hashes = { 0xD3753ADD } },
        { orig = "Mariner's Hwy", name = "Overseas Hwy (US-1)", hashes = { 0x28770812 } },
        { orig = "US-628", name = "Palmetto Expy (SR 826)", hashes = { 0x2B28DCAC } },
        { orig = "Southside Freeway", name = "Dolphin Expy (SR 836)", hashes = { 0x5ACEC7F7 } },
        { orig = "Decor District Freeway", name = "Julia Tuttle Fwy (I-195)", hashes = { 0xDAF54512 } },
        { orig = "Peacock Bay Freeway", name = "South Dixie Hwy (US-1)", hashes = { 0xE58F5D7E } },
        { orig = "Flamingo Pkwy", name = "Airport Expy (SR 112)", hashes = { 0x37897EBF } },
        -- Iconic Causeways & Bridges
        { orig = "MacAlister Causeway", name = "MacArthur Causeway", hashes = { 0xF4F5F9FA } },
        { orig = "Atlantic Causeway", name = "Julia Tuttle Causeway", hashes = { 0x560ED57D } },
        { orig = "Catalan Way", name = "Rickenbacker Causeway", hashes = { 0x1BF9C205 } },
        { orig = "Rialto Way", name = "Venetian Causeway", hashes = { 0xDFBD8CD9 } },
        { orig = "Port VC Bridge", name = "PortMiami Bridge", hashes = { 0x31F173F0 } },
        { orig = "Tequesta Bridge", name = "Brickell Avenue Bridge", hashes = { 0xBC4AEF05 } },
        { orig = "Evergreen Mall Bridge", name = "Sawgrass Mills Bridge", hashes = { 0xF3CE0510 } },
        { orig = "Keylime Causeway", name = "Seven Mile Bridge", hashes = { 0xF91FE532 } },
        -- Iconic Miami Boulevards & Avenues
        { orig = "Ocean Beach Rd", name = "Ocean Drive", hashes = { 0xEC4288DE } },
        { orig = "Ocean Sound Rd", name = "Collins Avenue", hashes = { 0xCC3B5CD0 } },
        { orig = "Washburn Ave", name = "Washington Avenue", hashes = { 0x6983EDE8 } },
        { orig = "Catalan Blvd", name = "Biscayne Boulevard", hashes = { 0x64BAE9FC } },
        { orig = "Del Rio Blvd", name = "Brickell Avenue", hashes = { 0x001AD01C } },
        { orig = "SW 8th St", name = "Calle Ocho (SW 8th St)", hashes = { 0x5231ECC7 } },
        { orig = "North Vice Ave", name = "North Miami Avenue", hashes = { 0xF77001EA } },
        { orig = "South Vice Ave", name = "South Miami Avenue", hashes = { 0x3ED9E4C1 } },
        { orig = "Coral Ave", name = "Coral Way (Miracle Mile)", hashes = { 0xA0A76358 } },
        { orig = "Seaview Blvd", name = "Las Olas Boulevard", hashes = { 0x850E7EA8 } },
    },
    -- Opt-in Extra Streets & Keys Bridges (set extra_streets = true if running standalone)
    extra_streets = {
        { orig = "Caledonia Blvd", name = "Alton Road", hashes = { 0x8BB5308F } },
        { orig = "Oleander Blvd", name = "Flagler Street", hashes = { 0x7184426A } },
        { orig = "Shoreline Dr", name = "Bayshore Drive", hashes = { 0x7E5CD729 } },
        { orig = "Bayside Dr", name = "Brickell Bay Drive", hashes = { 0x63DA9F82 } },
        { orig = "Starfish Way", name = "Star Island Drive", hashes = { 0x798A008D } },
        { orig = "Omega Pkwy", name = "Gratigny Pkwy (SR 924)", hashes = { 0x7B65D396 } },
        { orig = "Lento Causeway", name = "Jewfish Creek Bridge", hashes = { 0x922A1748 } },
        { orig = "Permit Causeway", name = "Channel Two Bridge", hashes = { 0xE76541BD } },
        { orig = "Draper Island Bridge", name = "Jolley Bridge", hashes = { 0xF4AEF558 } },
        { orig = "Salton St", name = "NW 36th St (Doral)", hashes = { 0x7E3CC914 } },
    },
}

return Config
