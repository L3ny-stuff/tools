-- Presets change colors together. Opacity and shadow preferences stay independent.
local hex = Color3.fromHex
local Presets = {}
Presets.pages = {
	{text = "Core", values = {"Default", "Light", "Dark", "Midnight", "Soft violet", "Forest", "Ember"}},
	{text = "Studio", values = {"Rosewood", "Glacier", "Sandstone", "Graphite", "Lagoon", "Plum"}},
	{text = "Earth", values = {"Cobalt", "Matcha", "Copper", "Mulberry", "Carbon", "Ochre"}},
	{text = "Calm", values = {"Spruce", "Iris", "Bordeaux", "Deep sea", "Sea salt", "Lilac"}},
	{text = "Day", values = {"Cotton", "Porcelain", "Olive", "Apricot", "Parchment", "Snow"}},
	{text = "Violet", values = {"Amethyst", "Blackberry", "Wisteria", "Orchid", "Heather", "Ultraviolet"}},
	{text = "Coast", values = {"Abyss", "Reef", "Tidepool", "Nautical", "Surf", "Driftwood"}},
	{text = "Grove", values = {"Cypress", "Basil", "Pistachio", "Verdigris", "Sage", "Lichen"}},
	{text = "Sunset", values = {"Cranberry", "Paprika", "Mango", "Sorbet", "Peony", "Saffron"}},
	{text = "Tech", values = {"Blueprint", "Electric", "Terminal", "Blueprint paper", "Inkstone", "Titanium"}},
}
Presets.names = {}
for _, page in ipairs(Presets.pages) do
	for _, name in ipairs(page.values) do table.insert(Presets.names, name) end
end

-- Window base, raised card and accent. Derive the other colors once so each
-- preset supplies every surface, including the two navigation backgrounds.
local swatches = {
	["Dark"] = {"0D0E15", "15151F", "658AFF"},
	["Midnight"] = {"0C1427", "18253D", "7FAEFF"},
	["Soft violet"] = {"211E2D", "302B43", "B8A2FF"},
	["Forest"] = {"111F1D", "1B312D", "74D8A6"},
	["Light"] = {"E8EEF6", "FCFEFF", "285CB6"},
	["Ember"] = {"211919", "342527", "FF9572"},
	["Rosewood"] = {"25191E", "3B2631", "F4A4B0"},
	["Glacier"] = {"101E2B", "1C3143", "84DAF8"},
	["Sandstone"] = {"ECE3D4", "FFFAF1", "915428"},
	["Graphite"] = {"17181A", "27292D", "B2C2DB"},
	["Lagoon"] = {"0F2028", "193440", "4ED6C9"},
	["Plum"] = {"22182A", "352541", "E0A0F1"},
	["Cobalt"] = {"101B32", "192F52", "72ABFF"},
	["Matcha"] = {"E6ECD8", "F9FCEF", "496E36"},
	["Copper"] = {"1F1D1B", "322B26", "F4AD77"},
	["Mulberry"] = {"231522", "3A2235", "F490C7"},
	["Carbon"] = {"0F1114", "1C1F24", "E6C67D"},
	["Ochre"] = {"252018", "373025", "E4BD64"},
	["Spruce"] = {"101F23", "1D3036", "7CCEB6"},
	["Iris"] = {"191A2B", "282A43", "A3A8FF"},
	["Bordeaux"] = {"25151C", "3B222A", "FF8C9F"},
	["Deep sea"] = {"0C1929", "132E44", "52CBCF"},
	["Sea salt"] = {"DFECEB", "F7FFFE", "176962"},
	["Lilac"] = {"EEE7F4", "FDFBFF", "71469D"},
	["Cotton"] = {"F2E7EB", "FFFBFC", "A24673"},
	["Porcelain"] = {"ECEFF3", "FFFFFF", "45617C"},
	["Olive"] = {"EAEBDC", "FCFCF4", "596B25"},
	["Apricot"] = {"F7E6D9", "FFF9F1", "A24623"},
	["Parchment"] = {"EEE6D1", "FFFBEF", "76551D"},
	["Snow"] = {"EDF3FB", "FFFFFF", "2665A3"},
	["Amethyst"] = {"1D172A", "30243F", "CA93FA"},
	["Blackberry"] = {"161425", "251F39", "BE9CFA"},
	["Wisteria"] = {"E7E5FA", "F9F8FF", "5945AE"},
	["Orchid"] = {"27172C", "40243F", "F58DE9"},
	["Heather"] = {"EDE3EA", "FCF7FB", "885279"},
	["Ultraviolet"] = {"121125", "241E48", "A18BFF"},
	["Abyss"] = {"071921", "102D36", "4CE4D3"},
	["Reef"] = {"102535", "1E3849", "FFAC92"},
	["Tidepool"] = {"DDEEF0", "F7FFFF", "09677C"},
	["Nautical"] = {"0D1C37", "193154", "83BAFF"},
	["Surf"] = {"E2F0FD", "FAFCFF", "1C62B2"},
	["Driftwood"] = {"242221", "36322F", "DAC1A2"},
	["Cypress"] = {"0B211D", "14382C", "6EDEAA"},
	["Basil"] = {"162217", "283626", "A6D682"},
	["Pistachio"] = {"EAF0D9", "FDFFF5", "4C7025"},
	["Verdigris"] = {"142626", "203E3B", "66D5C6"},
	["Sage"] = {"E1ECE3", "FAFFF9", "346548"},
	["Lichen"] = {"1F2419", "343B24", "CCDB7B"},
	["Cranberry"] = {"28151D", "432433", "FF89AF"},
	["Paprika"] = {"281A18", "412621", "FF8C6B"},
	["Mango"] = {"282119", "3D3123", "FFBF54"},
	["Sorbet"] = {"FAE6DF", "FFFAF7", "AD442B"},
	["Peony"] = {"F5E1EA", "FFF9FC", "A72F65"},
	["Saffron"] = {"F6EACC", "FFFBF0", "895813"},
	["Blueprint"] = {"101C32", "1C3252", "79A0FF"},
	["Electric"] = {"131828", "212A40", "51E4F3"},
	["Terminal"] = {"0C1715", "152A21", "77EBA2"},
	["Blueprint paper"] = {"E1E9F8", "F7FBFF", "294F9C"},
	["Inkstone"] = {"181C26", "292F3D", "A4BEDD"},
	["Titanium"] = {"E1E6EB", "F9FBFC", "475A72"},
}
local colors = {}
for name, codes in pairs(swatches) do
	local base, card, accent = hex(codes[1]), hex(codes[2]), hex(codes[3])
	local light = base.G > 0.55
	local ink = light and hex("101726") or hex("F6FAFF")
	local shade = light and hex("384357") or hex("02040B")
	colors[name] = {
		PrimaryColor = accent, Window = base, Section = card,
		PrimaryTextColor = card:Lerp(ink, 0.94),
		SecondaryTextColor = card:Lerp(ink, 0.80),
		Muted = card:Lerp(ink, light and 0.66 or 0.54),
		Page = base:Lerp(shade, light and 0.04 or 0.2),
		Rail = base:Lerp(accent, light and 0.09 or 0.045),
		Sidebar = base:Lerp(card, 0.68),
		TabOnColor = card:Lerp(accent, light and 0.18 or 0.26),
		Selected = card:Lerp(accent, light and 0.14 or 0.21),
		Control = light and base:Lerp(card, 0.12) or base:Lerp(shade, 0.24),
		Inactive = card:Lerp(ink, 0.29),
		Handle = light and accent or hex("FFFFFF"),
		Line = base:Lerp(shade, light and 0.17 or 0.48),
		Divider = card:Lerp(ink, light and 0.16 or 0.11),
		Shadow = light and base:Lerp(shade, 0.62) or shade,
	}
end

-- Dark keeps the navigation and page neutral. Saturated blue marks interaction.
colors.Dark = {
	Window=hex("0D0E15"), Rail=hex("090B12"), Sidebar=hex("101119"), Page=hex("0D0E15"),
	Section=hex("15151F"), Control=hex("1E1E2A"), Line=hex("1F202B"), Divider=hex("1D1E29"),
	PrimaryColor=hex("658AFF"), PrimaryTextColor=hex("F3F3FA"), SecondaryTextColor=hex("D4D4DF"),
	Muted=hex("9797A7"), Inactive=hex("444956"), Handle=hex("FFFFFF"),
	TabOnColor=hex("272732"), Selected=hex("2B2B3A"), Shadow=hex("010206"),
}

-- Style recipes and older profiles can use a palette outside the picker.
function Presets.has(name)
	return name == "Default" or colors[name] ~= nil
end

function Presets.apply(window, name)
	local palette = name == "Default" and window.defaults or colors[name]
	assert(palette, "Unknown preset")
	for key, color in pairs(palette) do
		if typeof(color) == "Color3" then window.Theme:setTheme(key, color) end
	end
	window.Theme:setTheme("Preset", name)
end

return Presets
