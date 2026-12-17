-- Presets change colors together. Opacity and shadow preferences stay independent.
local hex = Color3.fromHex
local Presets = {}
Presets.pages = {
	{text = "Core", values = {"Default", "Light", "Midnight", "Soft violet", "Forest", "Ember"}},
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

-- Each row sets window, card, accent, rail, sidebar, page, field, active tab and title.
-- Related ink and divider colors are computed once when the module loads.
local swatches = {
	["Light"] = {"F7F9FC", "FFFFFF", "2152B5", "E4EBF6", "F0F4FA", "E9EEF6", "EDF2F8", "D8E6FC", "101D32"},
	["Midnight"] = {"101826", "19263B", "93BBFF", "090F1B", "121E30", "0C1321", "0A1423", "243D65", "EBFAFF"},
	["Soft violet"] = {"241F31", "312B40", "D1B8FF", "1A1724", "292437", "201C2C", "191622", "443458", "FBF5FF"},
	["Forest"] = {"13231E", "1C3128", "8CD9A5", "0C1814", "152A20", "101E19", "0B1812", "204733", "F4FFE9"},
	["Ember"] = {"241A18", "342520", "FFA986", "191312", "2B1D18", "1E1614", "180F0D", "503025", "FFF1DF"},

	["Rosewood"] = {"281A20", "38252C", "F7A9B7", "1B1016", "2C1E25", "21161B", "1C1117", "53303F", "FFF3F0"},
	["Glacier"] = {"13222C", "203542", "88DCF8", "0F1A24", "172A36", "111D27", "091720", "20445B", "F0FDFF"},
	["Sandstone"] = {"F2EDE5", "FFFCF6", "8C4022", "E3D9CB", "ECE4D9", "EFE8DE", "F4EDE2", "F1DBC7", "33261B"},
	["Graphite"] = {"1C1D20", "27292D", "C9D2E0", "111214", "202124", "17181B", "121316", "3A3D44", "F6F7FA"},
	["Lagoon"] = {"0F242B", "19363B", "58E2CE", "0A1B21", "122D33", "0C1E26", "0A181E", "174B4C", "E7FFFD"},
	["Plum"] = {"281C2B", "39273D", "F0A4DD", "1C1321", "2D2033", "221827", "19101E", "512D50", "FFF1FA"},

	["Cobalt"] = {"0A1730", "142B4D", "83B7FF", "071022", "0F2140", "091426", "061327", "163969", "F2F8FF"},
	["Matcha"] = {"EEF1DF", "FBFDF2", "436026", "D9E2C0", "E6EBD4", "E9EFD8", "EDF2DE", "DCEAC1", "232E1A"},
	["Copper"] = {"211F1D", "302C28", "F6B682", "161614", "26231F", "1B1917", "131211", "493527", "FFF4E5"},
	["Mulberry"] = {"251724", "361F34", "FF94CB", "1B101C", "2D1A2C", "211320", "190D18", "522341", "FFF2FD"},
	["Carbon"] = {"121315", "1D1F21", "EDC579", "090A0C", "161719", "0F1012", "08090B", "3D3526", "FAF6EE"},
	["Ochre"] = {"282318", "37301E", "FADC81", "1A170F", "2E281C", "211D14", "17140D", "4D401D", "FFF9DD"},

	["Spruce"] = {"152627", "1F3534", "94D8C0", "0E1D1D", "182D2B", "11201F", "0A1818", "264740", "ECFFFA"},
	["Iris"] = {"1C1D2D", "282B43", "AEB8FF", "141525", "21233A", "181929", "111220", "343C68", "F4F5FF"},
	["Bordeaux"] = {"26161B", "372128", "FF9BA1", "1B0F13", "2F1A22", "211317", "170C10", "552432", "FFF4EC"},
	["Deep sea"] = {"091C2C", "102D45", "62D3EA", "071421", "0D2538", "081824", "05121D", "16445B", "EBFCFF"},
	["Sea salt"] = {"F2FAF9", "FCFFFF", "09645F", "D9EBE9", "E4F3F0", "EBF6F5", "E7F3F0", "CDEBE5", "123435"},
	["Lilac"] = {"F5F2FB", "FFFCFF", "654196", "E9E0F3", "F0EAF8", "EEE9F7", "F2EFF9", "E6DAF9", "2E2042"},

	["Cotton"] = {"FFF6F7", "FFFFFF", "A43062", "F6E0E6", "FCF0F3", "FBF0F3", "FEEEF3", "F8DAE7", "39222D"},
	["Porcelain"] = {"F7F6F4", "FFFFFF", "345675", "E6E7E9", "EFEFEE", "F0F1F3", "EEEFF1", "DCE7F1", "202A35"},
	["Olive"] = {"F0F0E5", "FDFDF6", "535F22", "DEE1C9", "EAEBDA", "E7EAD7", "F0F1E3", "E1E7BE", "292D1B"},
	["Apricot"] = {"FFF2E9", "FFFDF9", "A2371A", "FADBCD", "FFE9DA", "FAEBDF", "FCECDF", "FFDDC6", "412419"},
	["Parchment"] = {"F7F0DD", "FFFBF0", "74501A", "E8DCBF", "F0E6CE", "F2E9D3", "F6EFDE", "EDDEB9", "352A18"},
	["Snow"] = {"F9FBFF", "FFFFFF", "005BAD", "E1EBFA", "F1F6FE", "EFF5FD", "EBF3FD", "D9EBFF", "11243E"},

	["Amethyst"] = {"20182E", "2D2040", "D29BFF", "160F22", "261C38", "1A1426", "120D1B", "462962", "FBF4FF"},
	["Blackberry"] = {"171322", "231C35", "C1A2FF", "0F0B18", "1B162B", "120F1E", "0D0B16", "382958", "F9F5FF"},
	["Wisteria"] = {"EFEFFD", "FCFBFF", "4847A9", "DEDDF8", "E9E8FC", "E8E9FA", "EDEDFB", "DCDBFF", "222449"},
	["Orchid"] = {"2B172B", "3B2140", "FF9FE5", "1E1022", "301C36", "24132A", "190E1E", "562858", "FFF1FD"},
	["Heather"] = {"F4ECF2", "FFFBFE", "843F66", "E8D8E4", "EFE3EC", "EDE3EB", "F5EAF1", "EDD6E8", "362331"},
	["Ultraviolet"] = {"15132A", "211F3E", "B3A0FF", "0B0A1A", "191731", "100E22", "0C0A1C", "342B62", "F5F3FF"},

	["Abyss"] = {"081A21", "0F2A31", "51EBD5", "041116", "0C222A", "06151C", "040F14", "11463F", "E5FFFA"},
	["Reef"] = {"112331", "1B3444", "FFB397", "0C1926", "152B39", "0F1D29", "091722", "403841", "FFF8F1"},
	["Tidepool"] = {"E8F5F6", "FAFFFF", "075E71", "CFE7EA", "DBEFF1", "E1EFF1", "E4F2F3", "C5E8EC", "102F39"},
	["Nautical"] = {"0D1D33", "182F4A", "98C9FF", "081528", "122642", "0B192E", "081323", "244970", "F3F9FF"},
	["Surf"] = {"E7F5FF", "FBFEFF", "035A95", "CFE6F7", "DBEEFE", "E0F0FD", "E0F1FF", "CCE6FE", "112D45"},
	["Driftwood"] = {"272523", "34312F", "E7CFAB", "1C1B19", "2C2A27", "211F1E", "161514", "494035", "FFF9F0"},

	["Cypress"] = {"0F211B", "183326", "71EBAD", "081811", "12291F", "0B1B15", "07150F", "194731", "E9FFF1"},
	["Basil"] = {"182217", "253421", "ACDE82", "10180F", "1F2B1B", "141D13", "0D170C", "324927", "F5FFEB"},
	["Pistachio"] = {"EEF8E8", "FCFFF9", "356328", "D8EACA", "E4F1DA", "E7F4E0", "E6F4DF", "D2EDC1", "20321B"},
	["Verdigris"] = {"152322", "203432", "79D9CD", "0C1919", "192B2B", "111E1D", "0B1616", "254843", "ECFFFC"},
	["Sage"] = {"EDF4EE", "FBFFFB", "2F5A45", "D6E6DA", "E4F0E8", "E4EFE7", "E8F1E9", "CFE7D8", "1C332A"},
	["Lichen"] = {"22261C", "303724", "D4E581", "181C12", "282E20", "1B2016", "11160D", "434B26", "FCFFE9"},

	["Cranberry"] = {"29161E", "3A212B", "FF95AC", "1E0E16", "311A25", "22121A", "180A12", "56253B", "FFF5F7"},
	["Paprika"] = {"2D1A16", "3A2520", "FF9B81", "1D120F", "321F19", "251613", "1B0F0C", "532C21", "FFF0EA"},
	["Mango"] = {"292218", "392E1D", "FFC568", "1D180F", "302719", "231B12", "171109", "503718", "FFF8DF"},
	["Sorbet"] = {"FFF1EE", "FFFBFB", "A43430", "FAD7D0", "FEE5DF", "F9E9E4", "FDE9E6", "FFD9D4", "43211E"},
	["Peony"] = {"FDF0F5", "FFFEFF", "922056", "F3D6E4", "F9E5EE", "F8E7F0", "FCEAF3", "F6D5E5", "411E32"},
	["Saffron"] = {"FFF5DC", "FFFDF6", "80500B", "F1E2BA", "FBEECF", "F9EEDF", "FCEDD1", "F9E2AB", "392911"},

	["Blueprint"] = {"0E1D36", "142E52", "97B8FF", "0B172C", "132645", "0C192E", "091426", "1D3D71", "EFF7FF"},
	["Electric"] = {"121622", "1B2535", "50E5FF", "090F19", "161D2B", "0C111D", "080D17", "143B50", "EEFCFF"},
	["Terminal"] = {"0C1511", "13251E", "7AF4A8", "060D0B", "101D17", "09120F", "050D09", "15412B", "E3FFEF"},
	["Blueprint paper"] = {"ECF1FB", "FEFFFF", "234D9C", "D8E1F4", "E3EBFB", "E3ECF9", "E9F0FC", "D3E1FF", "182A4E"},
	["Inkstone"] = {"171C25", "262D39", "AAC6EC", "10151D", "1E2531", "141923", "101620", "31435D", "F2F7FF"},
	["Titanium"] = {"E9EDF2", "F9FBFD", "394E6B", "D7DFE8", "E2E7ED", "E0E6ED", "E7EDF4", "D3DDEB", "1A2432"},
}
local colors = {}
local white, deepShade = hex("FFFFFF"), hex("020409")
for name, codes in pairs(swatches) do
	local window, card, accent = hex(codes[1]), hex(codes[2]), hex(codes[3])
	local rail, sidebar, page = hex(codes[4]), hex(codes[5]), hex(codes[6])
	local control, tab, ink = hex(codes[7]), hex(codes[8]), hex(codes[9])
	local light = window.G > 0.55
	colors[name] = {
		Window = window, Section = card, PrimaryColor = accent,
		Rail = rail, Sidebar = sidebar, Page = page, Control = control,
		PrimaryTextColor = ink,
		SecondaryTextColor = card:Lerp(ink, light and 0.89 or 0.84),
		Muted = card:Lerp(ink, light and 0.77 or 0.65),
		TabOnColor = tab, Selected = card:Lerp(tab, 0.77),
		Inactive = card:Lerp(ink, light and 0.42 or 0.34),
		-- Keep the knob distinct from the switch track on light palettes too.
		Handle = white,
		Line = light and card:Lerp(ink, 0.17) or page:Lerp(deepShade, 0.38),
		Divider = card:Lerp(ink, light and 0.14 or 0.10),
		Shadow = light and page:Lerp(ink, 0.36) or page:Lerp(deepShade, 0.84),
	}
end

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
