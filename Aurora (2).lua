--[[
	Aurora UI Library  v3.1.0
	Glass window, grouped sections, rows with captions, live scheme + accent switching.

	Elements : Button, Toggle, Slider, Stepper, Progress, Input, Dropdown (single/multi,
	           searchable), Keybind, ColorPicker, Label, Paragraph, PlayerCard, PlayerDropdown
	Extras   : Graphite / Midnight / Porcelain schemes, accent colors, glass slider,
	           toast notifications, flags + config files, text hide/show hints,
	           icon sheet support, embedded grain + glow textures (executors)

	Full docs: see DOCS.md
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Aurora = {}
Aurora.Version = "3.1.0"
Aurora._active = {}

-- Textures. Filled in by Aurora:LoadAssets() when the environment can register files.
Aurora.Assets = {} -- noise, glow (content ids)

-- Your icon assets. Use the name anywhere an Icon is accepted: Icon = "auto"
Aurora.Icons = {
	auto = "rbxassetid://10709782230", -- bot
	hub = "rbxassetid://10734975692", -- swords
	level = "rbxassetid://10747363465", -- trending-up
	potion = "rbxassetid://10734883986", -- flask-conical
	sell = "rbxassetid://10709811110", -- coins
	misc = "rbxassetid://10734950309", -- settings
	search = "rbxassetid://10734943674", -- search
	minus = "rbxassetid://10734896206", -- minus
	close = "rbxassetid://10747384394", -- close
}

-- Optional icon sheet: 48px cells, 20 columns (Lucide set). Set Image to a content id
-- (see Aurora:UseIconSheet / Aurora:LoadAssets) and every name below becomes an Icon.
Aurora.IconSheet = {
	Image = nil,
	Cell = 48,
	Cols = 20,
	Map = {["house"]=0,["layout-dashboard"]=1,["gamepad-2"]=2,["crosshair"]=3,["eye"]=4,["eye-off"]=5,["wind"]=6,["users"]=7,["user"]=8,["globe"]=9,["earth"]=10,["settings"]=11,["settings-2"]=12,["search"]=13,["x"]=14,["minus"]=15,["plus"]=16,["check"]=17,["chevron-down"]=18,["chevron-up"]=19,["chevron-right"]=20,["chevron-left"]=21,["chevrons-up-down"]=22,["ellipsis"]=23,["sliders-horizontal"]=24,["palette"]=25,["keyboard"]=26,["bell"]=27,["save"]=28,["download"]=29,["upload"]=30,["trash-2"]=31,["copy"]=32,["refresh-cw"]=33,["rotate-ccw"]=34,["power"]=35,["shield"]=36,["shield-check"]=37,["zap"]=38,["sparkles"]=39,["film"]=40,["clapperboard"]=41,["volume-2"]=42,["volume-x"]=43,["play"]=44,["pause"]=45,["skip-forward"]=46,["user-check"]=47,["user-x"]=48,["map-pin"]=49,["navigation"]=50,["target"]=51,["scan"]=52,["bone"]=53,["heart-pulse"]=54,["ruler"]=55,["tag"]=56,["plane"]=57,["footprints"]=58,["arrow-up"]=59,["arrow-down"]=60,["arrow-right"]=61,["arrow-left"]=62,["ghost"]=63,["mouse-pointer-click"]=64,["mouse-pointer-2"]=65,["sun"]=66,["moon"]=67,["cloud-fog"]=68,["clock"]=69,["camera"]=70,["monitor"]=71,["gauge"]=72,["wifi"]=73,["server"]=74,["link"]=75,["log-out"]=76,["shuffle"]=77,["lock"]=78,["lock-open"]=79,["info"]=80,["triangle-alert"]=81,["circle-alert"]=82,["circle-check"]=83,["circle"]=84,["star"]=85,["pin"]=86,["command"]=87,["corner-down-left"]=88,["hand"]=89,["maximize-2"]=90,["minimize-2"]=91,["panel-left"]=92,["layers"]=93,["box"]=94,["package"]=95,["puzzle"]=96,["code"]=97,["terminal"]=98,["flask-conical"]=99,["wand-sparkles"]=100,["swords"]=101,["sword"]=102,["rocket"]=103,["flame"]=104,["contrast"]=105,["droplet"]=106,["droplets"]=107,["blend"]=108,["type"]=109,["history"]=110,["folder"]=111,["file-json"]=112,["clipboard"]=113,["clipboard-paste"]=114,["external-link"]=115,["grip-vertical"]=116,["filter"]=117,["list"]=118,["grid-2x2"]=119,["image"]=120,["music"]=121,["timer"]=122,["activity"]=123,["radar"]=124,["focus"]=125,["aperture"]=126,["scan-eye"]=127,["view"]=128,["binoculars"]=129,["locate"]=130,["locate-fixed"]=131,["route"]=132,["compass"]=133,["anchor"]=134,["feather"]=135,["square"]=136,["square-dashed"]=137,["person-standing"]=138,["move"]=139,["move-3d"]=140,["orbit"]=141,["trees"]=142,["mountain"]=143,["lightbulb"]=144,["sunrise"]=145,["bug"]=146,["wrench"]=147,["hammer"]=148,["cpu"]=149,["hard-drive"]=150,["database"]=151,["cloud"]=152,["cloud-download"]=153,["circle-dot"]=154,["dot"]=155,["badge-check"]=156,["crown"]=157,["gem"]=158,["trophy"]=159,["flag"]=160,["bookmark"]=161,["heart"]=162,["skull"]=163,["axe"]=164,["bomb"]=165,["car"]=166,["leaf"]=167,["snowflake"]=168,["plug"]=169,["radio"]=170,["signal"]=171,["fingerprint"]=172,["key-round"]=173,["key"]=174,["door-open"]=175,["app-window"]=176,["fullscreen"]=177,["expand"]=178,["shrink"]=179,["rotate-3d"]=180,["scaling"]=181,["pipette"]=182,["paintbrush"]=183,["brush"]=184,["eraser"]=185,["wand"]=186,["magnet"]=187,["waypoints"]=188,["git-branch"]=189,["share-2"]=190,["send"]=191,["message-circle"]=192,["at-sign"]=193,["hash"]=194,["circle-user"]=195,["user-round"]=196,["users-round"]=197,["id-card"]=198,["megaphone"]=199,["apple"]=200,["tree-pine"]=201,["sprout"]=202,["glasses"]=203,["scan-line"]=204,["vibrate"]=205,["proportions"]=206,["ratio"]=207,["spline"]=208,["arrow-up-right"]=209,["circle-play"]=210,["circle-pause"]=211,["circle-x"]=212,["circle-plus"]=213,["circle-minus"]=214,["toggle-left"]=215,["toggle-right"]=216,["text-cursor-input"]=217,["align-left"]=218,["monitor-smartphone"]=219,["smartphone"]=220,["tablet"]=221,["laptop"]=222,["mouse"]=223,["joystick"]=224,["dices"]=225,["swatch-book"]=226,["sun-moon"]=227,["paint-bucket"]=228,["square-mouse-pointer"]=229,["baseline"]=230,["skip-back"]=231,["repeat"]=232,["repeat-1"]=233,["list-plus"]=234,["list-music"]=235,["list-x"]=236,["headphones"]=237,["disc-3"]=238,["library"]=239,["layout-grid"]=240,["audio-lines"]=241,["folder-open"]=242,["file-music"]=243,["pencil"]=244,["heart-off"]=245},
}

-- 143 Lucide icons as ready-made image assets. Use the name: Icon = "crosshair"
-- (Lucide is ISC licensed; assets from Footagesus/Icons, MIT.)
Aurora.IconPack = {
	["activity"] = "rbxassetid://94212016861936",
	["arrow-down"] = "rbxassetid://98764963621439",
	["arrow-left"] = "rbxassetid://102531941843733",
	["arrow-right"] = "rbxassetid://113692007244654",
	["arrow-up"] = "rbxassetid://89282378235317",
	["at-sign"] = "rbxassetid://79059152889146",
	["badge-check"] = "rbxassetid://76078495178149",
	["bell"] = "rbxassetid://97392696311902",
	["bookmark"] = "rbxassetid://121093149326239",
	["bot"] = "rbxassetid://80451686744860",
	["box"] = "rbxassetid://101768155599700",
	["bug"] = "rbxassetid://83626408925438",
	["calendar"] = "rbxassetid://114792700814035",
	["camera"] = "rbxassetid://79950339943067",
	["car"] = "rbxassetid://121065933462582",
	["check"] = "rbxassetid://93898873302694",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-left"] = "rbxassetid://73780377692148",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-up"] = "rbxassetid://122444883127455",
	["circle"] = "rbxassetid://130359823580534",
	["circle-alert"] = "rbxassetid://83898160590116",
	["circle-check"] = "rbxassetid://85262178816537",
	["circle-user-round"] = "rbxassetid://95489465399880",
	["circle-x"] = "rbxassetid://76821953846248",
	["clock"] = "rbxassetid://121808839832144",
	["code"] = "rbxassetid://107380207681249",
	["coins"] = "rbxassetid://116510979641930",
	["compass"] = "rbxassetid://115123411028382",
	["copy"] = "rbxassetid://78979572434545",
	["cpu"] = "rbxassetid://77549309870247",
	["credit-card"] = "rbxassetid://99163352872346",
	["crosshair"] = "rbxassetid://134242818164054",
	["crown"] = "rbxassetid://127843403295538",
	["download"] = "rbxassetid://134814648082393",
	["droplet"] = "rbxassetid://100597455015098",
	["ellipsis"] = "rbxassetid://140019550645825",
	["external-link"] = "rbxassetid://129331830773832",
	["eye"] = "rbxassetid://100033680381365",
	["eye-off"] = "rbxassetid://135928786788378",
	["fast-forward"] = "rbxassetid://121615540167909",
	["file"] = "rbxassetid://74748492079329",
	["file-text"] = "rbxassetid://90496405707281",
	["fingerprint"] = "rbxassetid://112173305232811",
	["flag"] = "rbxassetid://78183383236196",
	["flame"] = "rbxassetid://98218034436456",
	["folder"] = "rbxassetid://80846616596607",
	["footprints"] = "rbxassetid://139192589041315",
	["funnel"] = "rbxassetid://108829540827529",
	["gamepad-2"] = "rbxassetid://92483947987410",
	["gauge"] = "rbxassetid://110273524101447",
	["gem"] = "rbxassetid://112904952151156",
	["ghost"] = "rbxassetid://113822048130017",
	["gift"] = "rbxassetid://109855212076373",
	["globe"] = "rbxassetid://114238209622913",
	["grip-vertical"] = "rbxassetid://137183678565296",
	["hammer"] = "rbxassetid://83545120140895",
	["hand"] = "rbxassetid://130703864968637",
	["hash"] = "rbxassetid://82890331678520",
	["heart"] = "rbxassetid://116559368303288",
	["house"] = "rbxassetid://98755624629571",
	["image"] = "rbxassetid://112751259236831",
	["info"] = "rbxassetid://124560466474914",
	["key"] = "rbxassetid://96510194465420",
	["key-round"] = "rbxassetid://83619031955390",
	["keyboard"] = "rbxassetid://121474456068237",
	["layers"] = "rbxassetid://81973586053257",
	["layout-grid"] = "rbxassetid://81344910161871",
	["leaf"] = "rbxassetid://119951075637174",
	["link"] = "rbxassetid://131607023382430",
	["list"] = "rbxassetid://113179976918783",
	["lock"] = "rbxassetid://134724289526879",
	["lock-open"] = "rbxassetid://93597915325122",
	["log-out"] = "rbxassetid://84895399304975",
	["mail"] = "rbxassetid://103945161245599",
	["map"] = "rbxassetid://95107167260947",
	["map-pin"] = "rbxassetid://84279202219901",
	["maximize-2"] = "rbxassetid://73085922906397",
	["menu"] = "rbxassetid://77021539815611",
	["message-circle"] = "rbxassetid://127255077587058",
	["mic"] = "rbxassetid://89640799126523",
	["minimize-2"] = "rbxassetid://116269596042539",
	["minus"] = "rbxassetid://118026365011536",
	["monitor"] = "rbxassetid://72664649203050",
	["moon"] = "rbxassetid://83380517901735",
	["mountain"] = "rbxassetid://73269957566415",
	["mouse-pointer-2"] = "rbxassetid://117093892862228",
	["move"] = "rbxassetid://116138709011735",
	["music"] = "rbxassetid://113343203848535",
	["package"] = "rbxassetid://97261141732706",
	["paintbrush"] = "rbxassetid://125572663700289",
	["palette"] = "rbxassetid://86350350950064",
	["panel-left"] = "rbxassetid://97419752870313",
	["pause"] = "rbxassetid://74873705394436",
	["person-standing"] = "rbxassetid://125020872044147",
	["pin"] = "rbxassetid://120978111007514",
	["pipette"] = "rbxassetid://133167932934404",
	["plane"] = "rbxassetid://126985561580989",
	["play"] = "rbxassetid://135609604299893",
	["plus"] = "rbxassetid://111774323017047",
	["power"] = "rbxassetid://96479131758775",
	["radar"] = "rbxassetid://138528222906635",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["rocket"] = "rbxassetid://87412317685854",
	["save"] = "rbxassetid://126116963775616",
	["scan"] = "rbxassetid://123104789658180",
	["search"] = "rbxassetid://121018724060431",
	["send"] = "rbxassetid://127751956873796",
	["settings"] = "rbxassetid://80758916183665",
	["shield"] = "rbxassetid://110987169760162",
	["shield-check"] = "rbxassetid://87354736164608",
	["shopping-cart"] = "rbxassetid://128420521375441",
	["skull"] = "rbxassetid://137726256442333",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["smartphone"] = "rbxassetid://96623008834511",
	["sparkles"] = "rbxassetid://138635884129147",
	["square"] = "rbxassetid://86304921356806",
	["star"] = "rbxassetid://136141469398409",
	["sun"] = "rbxassetid://110150589884127",
	["sword"] = "rbxassetid://124448418211665",
	["swords"] = "rbxassetid://81872698913435",
	["tag"] = "rbxassetid://129104970103940",
	["target"] = "rbxassetid://87563802520297",
	["terminal"] = "rbxassetid://106783148545356",
	["text-cursor-input"] = "rbxassetid://107551944047171",
	["ticket"] = "rbxassetid://126527071492145",
	["timer"] = "rbxassetid://85473888890506",
	["toggle-left"] = "rbxassetid://85887872573050",
	["trash-2"] = "rbxassetid://109843431391323",
	["triangle-alert"] = "rbxassetid://125920361880643",
	["trophy"] = "rbxassetid://131545003268773",
	["type"] = "rbxassetid://133543553793564",
	["upload"] = "rbxassetid://138212042425501",
	["user"] = "rbxassetid://81589895647169",
	["users"] = "rbxassetid://115398113982385",
	["video"] = "rbxassetid://107587444636945",
	["volume-2"] = "rbxassetid://89344380902620",
	["wallet"] = "rbxassetid://132331555762628",
	["wifi"] = "rbxassetid://104669375183960",
	["wind"] = "rbxassetid://114551690399915",
	["wrench"] = "rbxassetid://112148279212860",
	["x"] = "rbxassetid://110786993356448",
	["zap"] = "rbxassetid://130551565616516",
}

--// Schemes, accents, presets ----------------------------------------------------
local function hex(s)
	return Color3.fromHex(s)
end

Aurora.Schemes = {
	Graphite = {
		base = hex("0B0B0F"), ink = hex("F5F4EF"), sub = hex("A9A8B4"), faint = hex("6C6B77"),
		shadow = 0.42, fill = { 0.045, 0.075, 0.115 }, stroke = { 0.085, 0.16 }, dark = true,
	},
	Midnight = {
		base = hex("000000"), ink = hex("F5F4EF"), sub = hex("9E9DA9"), faint = hex("62616C"),
		shadow = 0.3, fill = { 0.055, 0.09, 0.13 }, stroke = { 0.10, 0.18 }, dark = true,
	},
	Porcelain = {
		base = hex("F3F2EE"), ink = hex("121216"), sub = hex("56555F"), faint = hex("8C8B95"),
		shadow = 0.72, fill = { 0.05, 0.08, 0.12 }, stroke = { 0.10, 0.18 }, dark = false,
	},
}

Aurora.Accents = {
	Ultraviolet = hex("8E7DFF"),
	Plum = hex("D6B0E4"),
	Azure = hex("4DA3FF"),
	Mint = hex("45DDA8"),
	Ember = hex("FF7A45"),
	Rose = hex("FF5C93"),
	Gold = hex("F2C14E"),
	Blood = hex("FF4B4B"),
	Bone = hex("EDEBE4"),
}

Aurora.Themes = {
	Plum = { Scheme = "Graphite", Accent = "Plum" },
	Graphite = { Scheme = "Graphite", Accent = "Ultraviolet" },
	Midnight = { Scheme = "Midnight", Accent = "Ultraviolet" },
	Porcelain = { Scheme = "Porcelain", Accent = "Ultraviolet" },
	Ocean = { Scheme = "Midnight", Accent = "Azure" },
	Rose = { Scheme = "Graphite", Accent = "Rose" },
	Emerald = { Scheme = "Graphite", Accent = "Mint" },
	Gold = { Scheme = "Graphite", Accent = "Gold" },
}

local KEYNAMES = {
	RightShift = "RShift", LeftShift = "LShift", RightControl = "RCtrl", LeftControl = "LCtrl",
	RightAlt = "RAlt", LeftAlt = "LAlt", Unknown = "None",
}

--// Helpers --------------------------------------------------------------------
local function copy(t)
	local n = {}
	for k, v in pairs(t) do
		n[k] = v
	end
	return n
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function luma(c)
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end

--// Palettes ---------------------------------------------------------------------
-- 16 ready-made palettes. Each entry lists: background, surface, card, raised, hover,
-- stroke, text, textMuted, accent, accentHover, onAccent, focus, success, warning, danger, info
Aurora.Palettes = {
	Midnight = { "0F1115", "14171C", "171A20", "1E222A", "272C36", "2A2F3A", "ECEEF2", "9BA3B2", "5B8DEF", "7AA3F5", "0B1220", "8FB4FF", "3FCF8E", "F5B74F", "F0616D", "5BB8F0" },
	Onyx = { "0A0A0A", "0F0F0F", "131313", "1A1A1A", "242424", "272727", "F2F2F2", "A0A0A0", "FFFFFF", "D9D9D9", "0A0A0A", "FFFFFF", "4ADE80", "FACC15", "F87171", "7DD3FC" },
	Rose = { "141012", "191416", "1D1719", "251D20", "30262A", "33282C", "F3ECEE", "B3A5AA", "F0527F", "F5749A", "1A0810", "FF9DB8", "4FD39A", "F2B45C", "F26D6D", "6DBBEF" },
	Aqua = { "0E1216", "12171C", "151B21", "1B232B", "232D37", "26313C", "E8F1F5", "96A7B3", "22D3EE", "5FE1F4", "04161A", "7DE9F8", "3FD68F", "F5BC55", "F26B76", "5CB6F2" },
	Ember = { "12100E", "171411", "1B1714", "231E1A", "2E2722", "322A24", "F4EEE8", "B1A498", "F08C3A", "F5A562", "1A0E04", "FFC08A", "57CF8A", "F2C14E", "F0655F", "66B5E8" },
	Forest = { "0D1210", "111714", "141B18", "1A231F", "222E28", "25322C", "E9F2EE", "97AAA1", "34D399", "5FE0B0", "04160F", "86EFC4", "4ADE80", "F0C050", "F0736C", "62B8EA" },
	Amethyst = { "100E16", "15121C", "181521", "201C2B", "2A2538", "2D283C", "EEEAF6", "A69FB8", "9D7BF5", "B397F8", "100824", "C9B5FF", "4FD6A0", "F3BD5A", "F26D7E", "6BB4F5" },
	Crimson = { "120E0F", "171213", "1B1516", "231B1D", "2E2326", "32272A", "F5ECED", "B3A2A5", "EF4444", "F36B6B", "1A0606", "FF9A9A", "4FCF8C", "F2B950", "FF7A7A", "6AB6EC" },
	Glacier = { "1B1F27", "20252E", "242A34", "2B323E", "353D4B", "3A4352", "ECEFF4", "ABB5C5", "88C0D0", "A3D3E0", "10202A", "B5E0EC", "A3BE8C", "EBCB8B", "E08A93", "81A1C1" },
	Daylight = { "F6F7F9", "EEF0F3", "FFFFFF", "E9ECF0", "DDE1E7", "D3D8DF", "14171C", "525B69", "2A66D9", "1F56BF", "FFFFFF", "2A66D9", "15803D", "B45309", "C92A3A", "0B6CAB" },
	OLED = { "000000", "050505", "0A0A0A", "121212", "1C1C1C", "222222", "F5F5F5", "A3A3A3", "7C9CFF", "9AB2FF", "050816", "AFC3FF", "4ADE80", "FACC15", "F87171", "7DD3FC" },
	Contrast = { "000000", "0A0A0A", "101010", "1A1A1A", "2A2A2A", "6B6B6B", "FFFFFF", "D6D6D6", "FFD400", "FFE14D", "000000", "FFFFFF", "3DFF7A", "FFB000", "FF5C5C", "5CC8FF" },
	Sunset = { "15100F", "1B1413", "201817", "2A201E", "352825", "3A2C29", "F8EEEA", "BFA9A2", "FF7A59", "FF9878", "1E0A04", "FFB49E", "5BD69A", "F7C25A", "F2666F", "6DBBEF" },
	Ocean = { "0B1220", "0F1829", "121C30", "18253D", "20304D", "243552", "E6EEF8", "93A6C0", "3B82F6", "60A5FA", "06101F", "93C5FD", "34D399", "FBBF24", "F87171", "38BDF8" },
	Aurora = { "0E1015", "12151C", "151922", "1C2130", "252B3D", "293046", "ECEFF7", "9EA6BC", "2DD4BF", "5EEAD4", "04201C", "99F6E4", "4ADE80", "F5C054", "F2707F", "818CF8" },
	Latte = { "F8F4EE", "F0EAE1", "FFFDF9", "EAE3D8", "E0D7C9", "D6CCBC", "1F1A14", "5E5448", "C2410C", "A3360A", "FFFFFF", "C2410C", "15803D", "A16207", "B91C1C", "0369A1" },
}
Aurora.PaletteOrder = { "Midnight", "Onyx", "Rose", "Aqua", "Ember", "Forest", "Amethyst", "Crimson", "Glacier", "Daylight", "OLED", "Contrast", "Sunset", "Ocean", "Aurora", "Latte" }

local PALETTE_ROLES = {
	"background", "surface", "card", "raised", "hover", "stroke", "text", "textMuted",
	"accent", "accentHover", "onAccent", "focus", "success", "warning", "danger", "info",
}

-- Registers a palette as a scheme and a theme preset. `colors` is an array of 16 hex
-- strings in the role order above, or a table keyed by role name (hex or Color3).
-- A name that is already taken gets " II" added. Returns the registered name.
function Aurora:AddPalette(name, colors)
	local col = {}
	for i, role in ipairs(PALETTE_ROLES) do
		local v = colors[role] or colors[i]
		col[role] = typeof(v) == "Color3" and v or hex(v)
	end
	local key = tostring(name)
	if Aurora.Schemes[key] or Aurora.Themes[key] then
		key = key .. " II"
	end
	local dark = luma(col.background) < 0.5
	Aurora.Schemes[key] = {
		base = col.background,
		ink = col.text,
		sub = col.textMuted,
		faint = col.textMuted:Lerp(col.background, 0.45),
		shadow = dark and 0.42 or 0.72,
		fill = dark and { 0.045, 0.075, 0.115 } or { 0.05, 0.08, 0.12 },
		stroke = dark and { 0.085, 0.16 } or { 0.10, 0.18 },
		dark = dark,
		ok = col.success, warn = col.warning, bad = col.danger, info = col.info,
	}
	Aurora.Themes[key] = { Scheme = key, Accent = col.accent, AccentInk = col.onAccent }
	return key
end

for _, n in ipairs(Aurora.PaletteOrder) do
	Aurora:AddPalette(n, Aurora.Palettes[n])
end

-- Every icon name that currently resolves (built-in names, the Lucide pack, and the sheet)
function Aurora:IconNames()
	local seen, out = {}, {}
	local function add(t)
		for k in pairs(t) do
			if not seen[k] then
				seen[k] = true
				table.insert(out, k)
			end
		end
	end
	add(Aurora.Icons)
	add(Aurora.IconPack)
	if Aurora.IconSheet.Image then
		add(Aurora.IconSheet.Map)
	end
	table.sort(out)
	return out
end

local function tween(obj, props, t, style, dir)
	local tw = TweenService:Create(
		obj,
		TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function create(class, props)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			o[k] = v
		end
	end
	if props and props.Parent then
		o.Parent = props.Parent
	end
	return o
end

local function corner(parent, r)
	return create("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent })
end

local function pad(parent, t, r, b, l)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r),
		PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l),
		Parent = parent,
	})
end

local function list(parent, dir, gap, h, v)
	return create("UIListLayout", {
		FillDirection = dir == "x" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = h or Enum.HorizontalAlignment.Left,
		VerticalAlignment = v or Enum.VerticalAlignment.Top,
		Parent = parent,
	})
end

-- NumberSequence from (time, transparency) pairs
local function seq(...)
	local a, pts = { ... }, {}
	for i = 1, #a, 2 do
		table.insert(pts, NumberSequenceKeypoint.new(a[i], a[i + 1]))
	end
	return NumberSequence.new(pts)
end

local function fire(cb, ...)
	if type(cb) ~= "function" then
		return
	end
	task.spawn(function(...)
		local ok, err = pcall(cb, ...)
		if not ok then
			warn("[Aurora] callback error: " .. tostring(err))
		end
	end, ...)
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function snapper(min, max, inc)
	local dec = tostring(inc):match("%.(%d+)")
	dec = dec and #dec or 0
	return function(v)
		v = math.clamp(v, min, max)
		v = min + math.floor((v - min) / inc + 0.5) * inc
		v = math.clamp(v, min, max)
		return tonumber(string.format("%." .. dec .. "f", v))
	end, dec
end

local function resolveParent(custom)
	if custom then
		return custom
	end
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

--// Fonts ------------------------------------------------------------------------
local function face(name, weight, style)
	local ok, f = pcall(Font.fromName, name, weight, style or Enum.FontStyle.Normal)
	if ok and f then
		return f
	end
	return Font.fromEnum(Enum.Font.Gotham)
end

local F = {
	text400 = face("BuilderSans", Enum.FontWeight.Regular),
	text500 = face("BuilderSans", Enum.FontWeight.Medium),
	text600 = face("BuilderSans", Enum.FontWeight.SemiBold),
	text700 = face("BuilderSans", Enum.FontWeight.Bold),
	mono400 = face("RobotoMono", Enum.FontWeight.Regular),
	mono500 = face("RobotoMono", Enum.FontWeight.Medium),
	serif = face("Merriweather", Enum.FontWeight.Regular),
	serifItalic = face("Merriweather", Enum.FontWeight.Regular, Enum.FontStyle.Italic),
	wideBold = face("BuilderExtended", Enum.FontWeight.Bold),
	wideBlack = face("BuilderExtended", Enum.FontWeight.Heavy),
}

local STYLE = {
	title = { "serif", 24 },
	heading = { "text600", 15 },
	label = { "text500", 14 },
	body = { "text400", 13 },
	caption = { "text400", 12 },
	eyebrow = { "wideBold", 10 },
	mono = { "mono400", 12 },
	button = { "text600", 13 },
	brand = { "wideBlack", 16 },
}

--// Icons ------------------------------------------------------------------------
local function iconSpec(ic)
	if type(ic) == "number" then
		return { Image = "rbxassetid://" .. ic }
	end
	if type(ic) ~= "string" then
		return nil
	end
	if Aurora.Icons[ic] then
		return { Image = Aurora.Icons[ic] }
	end
	ic = ic:gsub("^lucide:", "")
	if Aurora.IconPack[ic] then
		return { Image = Aurora.IconPack[ic] }
	end
	if ic:find("^rbxasset") or ic:find("^http") then
		return { Image = ic }
	end
	local sh = Aurora.IconSheet
	local idx = sh.Image and sh.Map[ic]
	if idx then
		local c = sh.Cell
		return {
			Image = sh.Image,
			Offset = Vector2.new((idx % sh.Cols) * c, math.floor(idx / sh.Cols) * c),
			Size = Vector2.new(c, c),
		}
	end
	return nil -- text glyphs / emoji are ignored on purpose (they render as squares)
end

local function makeIcon(ic, size, parent)
	local spec = iconSpec(ic)
	if not spec then
		return nil
	end
	local img = create("ImageLabel", {
		BackgroundTransparency = 1,
		Image = spec.Image,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(size, size),
		Parent = parent,
	})
	if spec.Offset then
		img.ImageRectOffset = spec.Offset
		img.ImageRectSize = spec.Size
	end
	return img
end

--// Embedded textures (grain + glow), registered through the executor's file API --------
local EMBED = {
	noise = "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",
	glow = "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",
}

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64decode(data)
	data = string.gsub(data, "[^" .. B64 .. "=]", "")
	local bits = string.gsub(data, ".", function(x)
		if x == "=" then
			return ""
		end
		local r, f = "", (string.find(B64, x, 1, true) - 1)
		for i = 6, 1, -1 do
			r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
		end
		return r
	end)
	return (string.gsub(bits, "%d%d%d?%d?%d?%d?%d?%d?", function(x)
		if #x ~= 8 then
			return ""
		end
		local c = 0
		for i = 1, 8 do
			c = c + (string.sub(x, i, i) == "1" and 2 ^ (8 - i) or 0)
		end
		return string.char(c)
	end))
end

local function canRegister()
	return type(writefile) == "function" and type(getcustomasset) == "function" and type(isfile) == "function"
end

local function ensureFolder(path)
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return
	end
	local p = ""
	for part in string.gmatch(path, "[^/]+") do
		p = p == "" and part or (p .. "/" .. part)
		if not isfolder(p) then
			makefolder(p)
		end
	end
end

-- Writes the embedded grain + glow textures and registers them. Safe to call many times.
-- Optionally pass a folder that already holds noise_*/glow_*/icons_*.png files to use instead.
function Aurora:LoadAssets(folder)
	if not canRegister() then
		return false
	end
	local ok = pcall(function()
		if folder and type(listfiles) == "function" and type(isfolder) == "function" then
			local dirs = { folder, folder .. "/img" }
			for _, dir in ipairs(dirs) do
				if isfolder(dir) then
					for _, f in ipairs(listfiles(dir)) do
						local name = tostring(f):match("([^/\\]+)%.png$")
						if name then
							local key = name:match("^(%a+)_") or name
							if key == "icons" then
								Aurora.IconSheet.Image = getcustomasset(f)
							elseif key == "noise" or key == "glow" then
								Aurora.Assets[key] = getcustomasset(f)
							end
						end
					end
				end
			end
		end
		for key, data in pairs(EMBED) do
			if not Aurora.Assets[key] then
				local path = "Aurora/img/" .. key .. ".png"
				if not isfile(path) then
					ensureFolder("Aurora/img")
					writefile(path, b64decode(data))
				end
				Aurora.Assets[key] = getcustomasset(path)
			end
		end
	end)
	return ok
end

-- Point the icon names at a sprite sheet (content id or a file path in the executor workspace)
function Aurora:UseIconSheet(imageOrPath, cell, cols)
	local img = imageOrPath
	if type(img) == "number" then
		img = "rbxassetid://" .. img
	elseif type(img) == "string" and not img:find("^rbxasset") and not img:find("^http") then
		if type(getcustomasset) ~= "function" then
			return false
		end
		local ok, id = pcall(getcustomasset, img)
		if not ok then
			return false
		end
		img = id
	end
	Aurora.IconSheet.Image = img
	Aurora.IconSheet.Cell = cell or Aurora.IconSheet.Cell
	Aurora.IconSheet.Cols = cols or Aurora.IconSheet.Cols
	return true
end

--// Theme tokens -----------------------------------------------------------------
local function tokens(st)
	local s = Aurora.Schemes[st.scheme] or Aurora.Schemes.Graphite
	local g = math.clamp(st.glass, 0, 1)
	local T = { dark = s.dark }
	T.base, T.ink, T.sub, T.faint = s.base, s.ink, s.sub, s.faint
	T.baseA = 1 - lerp(0.84, 0.975, g)
	T.panelA = 1 - lerp(0.34, 0.62, g)
	T.fill1A, T.fill2A, T.fill3A = 1 - s.fill[1], 1 - s.fill[2], 1 - s.fill[3]
	T.strokeA, T.stroke2A = 1 - s.stroke[1], 1 - s.stroke[2]
	T.accent = st.accent
	T.accentInk = st.accentInk or (luma(st.accent) > 0.62 and hex("101014") or Color3.new(1, 1, 1))
	T.accentSoftA = 0.84
	T.ok, T.warn, T.bad = s.ok or hex("52D6A0"), s.warn or hex("F4B45F"), s.bad or hex("FF6577")
	T.popover = s.base:Lerp(s.ink, s.dark and 0.07 or 0)
	T.white = Color3.new(1, 1, 1)
	local r = st.radius
	T.rWindow, T.rPanel, T.rCard = math.floor(26 * r), math.floor(19 * r), math.floor(16 * r)
	T.rControl, T.rSmall = math.floor(11 * r), math.floor(7 * r)
	return T
end

local function accentOf(v)
	if typeof(v) == "Color3" then
		return v
	end
	return Aurora.Accents[v]
end

-- merges a theme spec (preset name, or { Scheme, Accent, Glass, Radius }) into a state table
local function mergeSpec(state, spec)
	if type(spec) == "string" then
		local p = Aurora.Themes[spec] or Aurora.Themes.Plum
		state.scheme = p.Scheme
		state.accent = accentOf(p.Accent)
		state.accentInk = p.AccentInk
		return spec
	end
	if type(spec) == "table" then
		if spec.Scheme and Aurora.Schemes[spec.Scheme] then
			state.scheme = spec.Scheme
		end
		if spec.Accent and accentOf(spec.Accent) then
			state.accent = accentOf(spec.Accent)
			state.accentInk = spec.AccentInk
		end
		if spec.Glass then
			state.glass = spec.Glass
		end
		if spec.Radius then
			state.radius = spec.Radius
		end
		return "Custom"
	end
	return nil
end

--// Window ---------------------------------------------------------------------
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = setmetatable({}, { __index = Tab })
Section.__index = Section

function Window:_bind(inst, prop, key)
	inst[prop] = self.T[key]
	table.insert(self._themed, { inst, prop, key })
	return inst
end

function Window:_onTheme(inst, fn)
	table.insert(self._callbacks, { inst, fn })
end

function Window:_applyTheme(t)
	local alive = {}
	for _, b in ipairs(self._themed) do
		if b[1].Parent then
			table.insert(alive, b)
			tween(b[1], { [b[2]] = self.T[b[3]] }, t)
		end
	end
	self._themed = alive
	local cbs = {}
	for _, c in ipairs(self._callbacks) do
		if c[1].Parent then
			table.insert(cbs, c)
			c[2]()
		end
	end
	self._callbacks = cbs
end

function Window:_connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self._conns, c)
	return c
end

function Window:_text(parent, text, style, key, props)
	local spec = STYLE[style or "body"] or STYLE.body
	local l = create("TextLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = F[spec[1]],
		TextSize = spec[2],
		Text = text or "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = parent,
	})
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	self:_bind(l, "TextColor3", key or "ink")
	return l
end

-- a surface: ink at a low alpha (fill1A / fill2A / fill3A)
function Window:_surface(parent, props, radius, fillKey)
	local f = create("Frame", { BorderSizePixel = 0, Parent = parent })
	for k, v in pairs(props or {}) do
		f[k] = v
	end
	self:_bind(f, "BackgroundColor3", "ink")
	self:_bind(f, "BackgroundTransparency", fillKey or "fill1A")
	if radius then
		corner(f, radius)
	end
	return f
end

function Window:_stroke(parent, colorKey, alphaKey, thickness)
	local s = create("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
	self:_bind(s, "Color", colorKey or "ink")
	self:_bind(s, "Transparency", alphaKey or "strokeA")
	return s
end

-- glass finish: fine grain, a top sheen and a rim that catches light
function Window:_glassFinish(frame, radius, o)
	o = o or {}
	local noise = Aurora.Assets.noise
	if noise and o.grain ~= false then
		local g = create("ImageLabel", {
			BackgroundTransparency = 1,
			Image = noise,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(128, 128),
			ImageTransparency = o.grainAlpha or 0.955,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			Active = false,
			Parent = frame,
		})
		corner(g, radius)
	end
	local sheen = create("Frame", {
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Parent = frame,
	})
	corner(sheen, radius)
	create("UIGradient", { Rotation = 90, Transparency = seq(0, o.sheenAlpha or 0.93, 0.45, 1, 1, 1), Parent = sheen })
	local rim = create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = 1,
		Color = Color3.new(1, 1, 1),
		Parent = frame,
	})
	create("UIGradient", {
		Rotation = 52,
		Transparency = seq(0, o.rimHi or 0.55, 0.32, 0.9, 0.68, 0.93, 1, o.rimLo or 0.72),
		Parent = rim,
	})
	return rim
end

function Window:_flag(name, obj)
	if name then
		self.Flags[name] = obj
	end
end

function Window:_refreshHints()
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local key = KEYNAMES[self._toggleKey.Name] or self._toggleKey.Name
	if self._hintChip then
		self._hintChip.Text = touch and "Tap" or key
	end
	if self._opener then
		self._opener.Text = touch and ("Tap to open " .. self._name) or (key .. " to open " .. self._name)
	end
end

-- drawn chevron (no font glyph). rot: 0 = down, -90 = right. Position by its center.
function Window:_chevron(parent, key, rot)
	local c = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Rotation = rot or 0,
		Parent = parent,
	})
	for _, side in ipairs({ -1, 1 }) do
		local bar = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(side == -1 and 3 or 9, 3),
			Size = UDim2.fromOffset(2, 8),
			BorderSizePixel = 0,
			Rotation = side == -1 and -45 or 45,
			Parent = c,
		})
		corner(bar, 2)
		self:_bind(bar, "BackgroundColor3", key)
	end
	return c
end

function Aurora:CreateWindow(opts)
	opts = opts or {}

	local self = setmetatable({
		State = { scheme = "Graphite", accent = Aurora.Accents.Plum, glass = 0.6, radius = 1 },
		ThemeName = "Plum",
		Flags = {},
		Tabs = {},
		Visible = true,
		_name = tostring(opts.Name or "Aurora"),
		_themed = {},
		_callbacks = {},
		_conns = {},
		_notifOrder = 0,
		_toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift,
	}, Window)

	local named = mergeSpec(self.State, opts.Theme == nil and "Plum" or opts.Theme)
	self.ThemeName = named or "Plum"
	if opts.Glass then
		self.State.glass = opts.Glass
	end
	self.T = tokens(self.State)
	local T = self.T

	if opts.Assets ~= false then
		Aurora:LoadAssets(opts.AssetFolder)
	end

	local parent = resolveParent(opts.Parent)
	local guiName = "Aurora_" .. self._name

	-- Re-running a script replaces the old window instead of stacking a second one
	local previous = Aurora._active[guiName]
	if previous then
		previous:Destroy(true)
	end
	Aurora._active[guiName] = self

	local folderName = tostring(opts.ConfigFolder or ("Aurora/" .. self._name))
	self._configFolder = (folderName:gsub("[^%w_%-/ ]", "_"))

	local gui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
		Parent = parent,
	})
	self.Gui = gui
	gui.Destroying:Connect(function()
		for _, c in ipairs(self._conns) do
			c:Disconnect()
		end
		self._conns = {}
		if Aurora._active[guiName] == self then
			Aurora._active[guiName] = nil
		end
	end)

	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local W = math.min(opts.Size and opts.Size.X or 720, vp.X - 24)
	local H = math.min(opts.Size and opts.Size.Y or 480, vp.Y - 24)
	self._width, self._height = W, H
	local sbw = W < 600 and 148 or 192

	--// Window (glass)
	local main = create("CanvasGroup", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H),
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = gui,
	})
	self:_bind(main, "BackgroundColor3", "base")
	self:_bind(main, "BackgroundTransparency", "baseA")
	corner(main, T.rWindow)
	local uiScale = create("UIScale", { Scale = 0.94, Parent = main })
	self.Main = main
	self._scale = uiScale

	-- accent glow behind the sidebar
	if Aurora.Assets.glow then
		local glow = create("ImageLabel", {
			BackgroundTransparency = 1,
			Image = Aurora.Assets.glow,
			Size = UDim2.fromOffset(460, 460),
			Position = UDim2.fromOffset(-190, H - 270),
			ImageTransparency = 0.82,
			ZIndex = 0,
			Parent = main,
		})
		self:_bind(glow, "ImageColor3", "accent")
	else
		local glow = create("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 0, Parent = main })
		self:_bind(glow, "BackgroundColor3", "accent")
		create("UIGradient", { Rotation = 135, Transparency = seq(0, 1, 1, 0.9), Parent = glow })
	end
	self:_glassFinish(main, T.rWindow)

	--// Sidebar panel
	local side = self:_surface(main, {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(sbw, H - 24),
	}, T.rPanel, "fill1A")
	self:_stroke(side)
	self._side = side

	-- brand
	local logoX = 16
	local logoIcon = opts.Icon
	if logoIcon == nil then
		logoIcon = "hub"
	end
	if logoIcon then
		local ic = makeIcon(logoIcon, 22, side)
		if ic then
			ic.Position = UDim2.fromOffset(16, 17)
			self:_bind(ic, "ImageColor3", "accent")
			logoX = 46
		end
	end
	local brand = self:_text(side, self._name, "brand", "ink", {
		Position = UDim2.fromOffset(logoX, 14), Size = UDim2.fromOffset(sbw - logoX - 10, 22), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	if opts.Subtitle and opts.Subtitle ~= "" then
		self:_text(side, opts.Subtitle, "caption", "sub", {
			Position = UDim2.fromOffset(logoX, 35), Size = UDim2.fromOffset(sbw - logoX - 10, 14), TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end
	local brandRule = self:_surface(side, {
		Position = UDim2.fromOffset(14, 62), Size = UDim2.new(1, -28, 0, 1),
	}, nil, "strokeA")

	-- nav list
	local nav = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 70),
		Size = UDim2.new(1, 0, 1, -122),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = side,
	})
	list(nav, "y", 4)
	pad(nav, 6, 10, 6, 10)
	self._nav = nav

	-- hide hint (text, bottom of the sidebar)
	local hint = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -14),
		Size = UDim2.fromOffset(sbw - 28, 26),
		BackgroundTransparency = 1,
		Parent = side,
	})
	list(hint, "x", 8, nil, Enum.VerticalAlignment.Center)
	local chip = create("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		Text = "",
		FontFace = F.mono400,
		TextSize = 11,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Parent = hint,
	})
	self:_bind(chip, "TextColor3", "sub")
	self:_bind(chip, "BackgroundColor3", "ink")
	self:_bind(chip, "BackgroundTransparency", "fill2A")
	corner(chip, 6)
	pad(chip, 0, 7, 0, 7)
	local hintText = self:_text(hint, "to hide", "caption", "faint", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), LayoutOrder = 2 })
	local hintBtn = create("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = hint,
	})
	hintBtn.MouseButton1Click:Connect(function()
		self:SetVisible(false)
	end)
	self._hintChip = chip

	--// Header
	local cx = sbw + 36
	local title = self:_text(main, "", "title", "ink", {
		Position = UDim2.fromOffset(cx, 20), Size = UDim2.fromOffset(W - cx - 64, 30), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local subtitle = self:_text(main, "", "caption", "sub", {
		Position = UDim2.fromOffset(cx, 52), Size = UDim2.fromOffset(W - cx - 64, 16), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self._title, self._subtitle = title, subtitle

	--// Content area
	local content = create("Frame", {
		Position = UDim2.fromOffset(sbw + 24, 80),
		Size = UDim2.fromOffset(W - sbw - 36, H - 92),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = main,
	})
	self._content = content

	--// Drag zone (top strip, above the brand and the header)
	local dragZone = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 74),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 2,
		Parent = main,
	})

	--// Close (hides the window)
	local closeBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 18),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = main,
	})
	local closeIcon = makeIcon("close", 18, closeBtn)
	if closeIcon then
		closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		closeIcon.Position = UDim2.fromScale(0.5, 0.5)
		closeIcon.ZIndex = 6
		self:_bind(closeIcon, "ImageColor3", "sub")
		closeBtn.MouseEnter:Connect(function()
			tween(closeIcon, { ImageColor3 = self.T.ink }, 0.15)
		end)
		closeBtn.MouseLeave:Connect(function()
			tween(closeIcon, { ImageColor3 = self.T.sub }, 0.15)
		end)
	end
	closeBtn.MouseButton1Click:Connect(function()
		self:SetVisible(false)
	end)

	--// Dragging
	local dragging, dragStart, startPos
	dragZone.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	self:_connect(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			tween(main, {
				Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y),
			}, 0.08)
		end
	end)

	--// Toggle key
	self:_connect(UserInputService.InputBegan, function(input, gp)
		if not gp and input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode == self._toggleKey then
			self:SetVisible(not self.Visible)
		end
	end)

	--// Text opener (shown while the window is hidden)
	if opts.Opener ~= false then
		local opener = create("TextButton", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 16, 1, -16),
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromOffset(0, 0),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			FontFace = F.text500,
			TextSize = 12,
			Visible = false,
			Parent = gui,
		})
		self:_bind(opener, "BackgroundColor3", "popover")
		self:_bind(opener, "TextColor3", "sub")
		corner(opener, 100)
		self:_stroke(opener)
		pad(opener, 8, 14, 8, 14)
		opener.MouseEnter:Connect(function()
			tween(opener, { TextColor3 = self.T.ink }, 0.15)
		end)
		opener.MouseLeave:Connect(function()
			tween(opener, { TextColor3 = self.T.sub }, 0.15)
		end)
		opener.MouseButton1Click:Connect(function()
			self:SetVisible(true)
		end)
		self._opener = opener
	end
	self:_refreshHints()

	--// Toast holder
	local holder = create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 310, 1, -32),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	list(holder, "y", 8, nil, Enum.VerticalAlignment.Bottom)
	self._notifHolder = holder

	--// Intro
	tween(uiScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
	tween(main, { GroupTransparency = 0 }, 0.3)

	return self
end

--// Window API -----------------------------------------------------------------
function Window:SetVisible(v)
	self.Visible = v
	if v then
		if self._opener then
			self._opener.Visible = false
		end
		self.Main.Visible = true
		tween(self._scale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
		tween(self.Main, { GroupTransparency = 0 }, 0.25)
	else
		tween(self._scale, { Scale = 0.95 }, 0.2)
		tween(self.Main, { GroupTransparency = 1 }, 0.2)
		task.delay(0.2, function()
			if not self.Visible then
				self.Main.Visible = false
				if self._opener then
					self._opener.Visible = true
				end
			end
		end)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetToggleKey(key)
	self._toggleKey = key
	self:_refreshHints()
end

function Window:_restyle(t)
	self.T = tokens(self.State)
	self:_applyTheme(t or 0.35)
end

-- SetTheme("Plum") | SetTheme({ Scheme = "Midnight", Accent = "Azure", Glass = 0.4 })
function Window:SetTheme(spec)
	local name = mergeSpec(self.State, spec)
	self.ThemeName = name or self.ThemeName
	self:_restyle(0.35)
end

function Window:SetScheme(name)
	assert(Aurora.Schemes[name], "[Aurora] Unknown scheme: " .. tostring(name))
	self.State.scheme = name
	self.ThemeName = "Custom"
	self:_restyle(0.35)
end

function Window:SetAccent(colorOrName)
	local c = accentOf(colorOrName)
	assert(c, "[Aurora] Unknown accent: " .. tostring(colorOrName))
	self.State.accent = c
	self.State.accentInk = nil
	self.ThemeName = "Custom"
	self:_restyle(0.25)
end

function Window:SetGlass(v)
	self.State.glass = math.clamp(v, 0, 1)
	self:_restyle(0.25)
end

function Window:Destroy(instant)
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	self._conns = {}
	if instant then
		self.Gui:Destroy()
		return
	end
	tween(self.Main, { GroupTransparency = 1 }, 0.2)
	tween(self._scale, { Scale = 0.92 }, 0.2)
	if self._opener then
		self._opener.Visible = false
	end
	task.delay(0.22, function()
		self.Gui:Destroy()
	end)
end

function Window:Notify(o)
	o = o or {}
	local dur = o.Duration or 4
	self._notifOrder = self._notifOrder + 1
	local T = self.T

	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._notifOrder,
		Parent = self._notifHolder,
	})
	local card = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(340, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundTransparency = 0.04,
		Parent = wrap,
	})
	self:_bind(card, "BackgroundColor3", "popover")
	corner(card, T.rCard)
	self:_stroke(card)
	self:_glassFinish(card, T.rCard, { grain = false })

	local inner = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = card,
	})
	local leftPad = 16
	local ic = o.Icon and makeIcon(o.Icon, 18, inner)
	if ic then
		ic.Position = UDim2.fromOffset(16, 14)
		self:_bind(ic, "ImageColor3", "accent")
		leftPad = 44
	end
	local body = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = inner,
	})
	pad(body, 13, 16, 16, leftPad)
	list(body, "y", 3)
	self:_text(body, o.Title or "Notification", "heading", "ink", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1,
	})
	if o.Content then
		self:_text(body, o.Content, "caption", "sub", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2,
		})
	end

	local bar = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		Parent = card,
	})
	self:_bind(bar, "BackgroundColor3", "accent")

	tween(card, { Position = UDim2.fromOffset(0, 0) }, 0.45)
	tween(bar, { Size = UDim2.new(0, 0, 0, 2) }, dur, Enum.EasingStyle.Linear)
	task.delay(dur, function()
		if card.Parent then
			tween(card, { Position = UDim2.fromOffset(340, 0) }, 0.3)
			task.delay(0.32, function()
				wrap:Destroy()
			end)
		end
	end)
end

function Window:GetFlag(name)
	local o = self.Flags[name]
	return o and o:Get()
end

function Window:GetConfig()
	local cfg = {}
	for name, obj in pairs(self.Flags) do
		local v = obj:Get()
		if typeof(v) == "Color3" then
			v = { __color = { v.R, v.G, v.B } }
		elseif typeof(v) == "EnumItem" then
			v = { __key = v.Name }
		end
		cfg[name] = v
	end
	return cfg
end

function Window:LoadConfig(cfg)
	for name, v in pairs(cfg) do
		local obj = self.Flags[name]
		if obj then
			if type(v) == "table" and v.__color then
				v = Color3.new(table.unpack(v.__color))
			elseif type(v) == "table" and v.__key then
				v = Enum.KeyCode[v.__key]
			end
			obj:Set(v)
		end
	end
end

--// File configs (only where writefile/readfile exist, e.g. executors) ----------------
local function cleanName(name)
	return (tostring(name or "default"):gsub("[^%w_%- ]", "_"))
end

function Window:CanSaveFiles()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

function Window:SaveConfig(name)
	if not self:CanSaveFiles() then
		return false, "This environment has no file functions (writefile/readfile)."
	end
	local ok, err = pcall(function()
		ensureFolder(self._configFolder)
		writefile(self._configFolder .. "/" .. cleanName(name) .. ".json", HttpService:JSONEncode(self:GetConfig()))
	end)
	return ok, ok and nil or tostring(err)
end

function Window:LoadConfigFile(name)
	if not self:CanSaveFiles() then
		return false, "This environment has no file functions (writefile/readfile)."
	end
	local path = self._configFolder .. "/" .. cleanName(name) .. ".json"
	if not isfile(path) then
		return false, "Config not found: " .. cleanName(name)
	end
	local ok, err = pcall(function()
		self:LoadConfig(HttpService:JSONDecode(readfile(path)))
	end)
	return ok, ok and nil or tostring(err)
end

function Window:ListConfigs()
	local out = {}
	if type(listfiles) ~= "function" or type(isfolder) ~= "function" or not isfolder(self._configFolder) then
		return out
	end
	local ok, files = pcall(listfiles, self._configFolder)
	if ok then
		for _, f in ipairs(files) do
			local n = tostring(f):match("([^/\\]+)%.json$")
			if n then
				table.insert(out, n)
			end
		end
	end
	table.sort(out)
	return out
end

--// Tabs -----------------------------------------------------------------------
function Window:SelectTab(tab)
	for _, t in ipairs(self.Tabs) do
		t:_setActive(t == tab)
	end
end

-- CreateTab("Name", icon?, "Description"?)  or  CreateTab({ Name =, Icon =, Description = })
function Window:CreateTab(name, icon, description)
	if type(name) == "table" then
		icon, description, name = name.Icon, name.Description, name.Name
	end
	name = tostring(name or "Tab")

	local w = self
	local tab = setmetatable({ Window = w, Name = name, Description = description, _order = 0, _active = false }, Tab)

	local btn = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 38),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		LayoutOrder = #w.Tabs + 1,
		Parent = w._nav,
	})
	w:_bind(btn, "BackgroundColor3", "accent")
	btn.BackgroundTransparency = 1
	corner(btn, w.T.rControl)

	local iconObj
	local labelX = 14
	if icon then
		iconObj = makeIcon(icon, 17, btn)
		if iconObj then
			iconObj.AnchorPoint = Vector2.new(0, 0.5)
			iconObj.Position = UDim2.new(0, 13, 0.5, 0)
			iconObj.ImageColor3 = w.T.sub
			labelX = 40
		end
	end
	local label = create("TextLabel", {
		Position = UDim2.fromOffset(labelX, 0),
		Size = UDim2.new(1, -(labelX + 8), 1, 0),
		BackgroundTransparency = 1,
		Text = name,
		FontFace = F.text500,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = w.T.sub,
		Parent = btn,
	})

	local page = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.5,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = w._content,
	})
	w:_bind(page, "ScrollBarImageColor3", "accent")
	list(page, "y", 18)
	pad(page, 2, 10, 14, 0)

	tab.Button, tab.Label, tab.Page = btn, label, page

	function tab:_render(t)
		local T = w.T
		tween(label, { TextColor3 = self._active and T.ink or T.sub }, t)
		if iconObj then
			tween(iconObj, { ImageColor3 = self._active and T.accent or T.sub }, t)
		end
		tween(btn, { BackgroundTransparency = self._active and T.accentSoftA or 1 }, t)
	end

	function tab:_setActive(active)
		local changed = self._active ~= active
		self._active = active
		page.Visible = active
		if active then
			w._title.Text = self.Name
			w._subtitle.Text = self.Description or ""
			if changed then
				page.Position = UDim2.fromOffset(0, 12)
				tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.35)
			end
		end
		self:_render(0.2)
	end

	w:_onTheme(btn, function()
		tab:_render(0.3)
	end)
	btn.MouseEnter:Connect(function()
		if not tab._active then
			tween(label, { TextColor3 = w.T.ink }, 0.15)
			tween(btn, { BackgroundTransparency = 0.94 }, 0.15)
		end
	end)
	btn.MouseLeave:Connect(function()
		tab:_render(0.15)
	end)
	btn.MouseButton1Click:Connect(function()
		w:SelectTab(tab)
	end)

	table.insert(w.Tabs, tab)
	if #w.Tabs == 1 then
		w:SelectTab(tab)
	end
	return tab
end

--// Sections: a rounded card holding rows separated by hairlines --------------------
function Tab:_sec()
	if not self._section then
		self._section = self:CreateSection()
	end
	return self._section
end

function Section:_sec()
	return self
end

-- Tab:CreateSection("Name", "optional caption") returns a section with the same Create* methods.
-- Elements made straight on the tab land in the most recent section.
function Tab:CreateSection(name, caption)
	local w = self.Window
	self._order = self._order + 1
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		Parent = self.Page,
	})
	list(holder, "y", 8)

	if name and name ~= "" then
		local head = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = holder,
		})
		pad(head, 0, 0, 0, 6)
		list(head, "y", 2)
		w:_text(head, string.upper(name), "eyebrow", "faint", { Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 1 })
		if caption and caption ~= "" then
			w:_text(head, caption, "caption", "sub", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2,
			})
		end
	end

	local card = w:_surface(holder, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		LayoutOrder = 2,
	}, w.T.rCard, "fill1A")
	w:_stroke(card)
	list(card, "y", 0)

	local sec = setmetatable({ Window = w, Page = self.Page, Body = card, Holder = holder, Tab = self, _count = 0, _order = 1000 }, Section)
	self._section = sec
	function sec:SetVisible(v)
		holder.Visible = v
	end
	function sec:Destroy()
		holder:Destroy()
	end
	return sec
end

--// Row builder ----------------------------------------------------------------------
-- spec: Name, Description, Icon. controlW: pixels reserved for the right-hand slot.
-- Returns { Row, Head, Left, Slot, Label, Desc, Pad, Hit(), Extra(height) }
function Section:_row(spec, controlW, clickable)
	local w = self.Window
	self._count = self._count + 1

	local row = create("Frame", {
		Name = spec.Name or "Row",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._count,
		Parent = self.Body,
	})
	list(row, "y", 0)

	local head = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = row,
	})
	if self._count > 1 then
		w:_surface(head, { Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0), ZIndex = 2 }, nil, "strokeA")
	end
	local wash = create("Frame", {
		Size = UDim2.new(1, -8, 1, -6),
		Position = UDim2.fromOffset(4, 3),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = head,
	})
	w:_bind(wash, "BackgroundColor3", "ink")
	corner(wash, w.T.rSmall)

	local left = create("Frame", {
		Size = UDim2.new(1, -((controlW or 150) + 30), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = head,
	})
	local lp = pad(left, 12, 0, 12, 14)
	list(left, "y", 2)

	local icon = spec.Icon and makeIcon(spec.Icon, 17, head)
	if icon then
		icon.Position = UDim2.fromOffset(14, 13)
		w:_bind(icon, "ImageColor3", "sub")
		lp.PaddingLeft = UDim.new(0, 42)
	end

	local label = w:_text(left, spec.Name or "", "label", "ink", {
		Size = UDim2.new(1, 0, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1,
	})
	local desc
	if spec.Description and spec.Description ~= "" then
		desc = w:_text(left, spec.Description, "caption", "sub", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2, LineHeight = 1.15,
		})
	end

	local slot = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 0),
		Size = UDim2.fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = head,
	})
	list(slot, "x", 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local api = { Row = row, Head = head, Left = left, Slot = slot, Label = label, Desc = desc, Pad = lp, Wash = wash }

	function api.hover(on)
		tween(wash, { BackgroundTransparency = on and 0.93 or 1 }, 0.15)
	end
	function api.flash()
		wash.BackgroundColor3 = w.T.accent
		wash.BackgroundTransparency = 0.86
		tween(wash, { BackgroundTransparency = 1 }, 0.6)
		task.delay(0.65, function()
			if wash.Parent then
				wash.BackgroundColor3 = w.T.ink
			end
		end)
	end
	if clickable then
		local hit = create("TextButton", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3, Parent = head,
		})
		hit.MouseEnter:Connect(function()
			api.hover(true)
		end)
		hit.MouseLeave:Connect(function()
			api.hover(false)
		end)
		api.Hit = hit
	end
	-- extra area under the row (slider tracks, dropdown lists, color panels)
	function api.Extra(height)
		return create("Frame", {
			Size = UDim2.new(1, 0, 0, height or 0), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 2, Parent = row,
		})
	end
	function api.SetName(t)
		label.Text = t
	end
	return api
end

local function finish(obj, row)
	function obj:Destroy()
		row.Row:Destroy()
	end
	function obj:SetVisible(v)
		row.Row.Visible = v
	end
	function obj:SetName(t)
		row.SetName(t)
	end
	return obj
end

--// Label / Paragraph -----------------------------------------------------------------
function Tab:CreateLabel(o)
	local sec = self:_sec()
	local text = type(o) == "table" and (o.Text or o.Name) or o or "Label"
	local row = sec:_row({ Name = text }, 60)
	local obj = {}
	function obj:Set(t)
		row.Label.Text = t
	end
	return finish(obj, row)
end

function Tab:CreateParagraph(o)
	local sec = self:_sec()
	o = o or {}
	local row = sec:_row({ Name = o.Title or "Info", Description = o.Content or " ", Icon = o.Icon }, 0)
	local obj = {}
	function obj:Set(title, content)
		if title then
			row.Label.Text = title
		end
		if content and row.Desc then
			row.Desc.Text = content
		end
	end
	return finish(obj, row)
end

--// Button -------------------------------------------------------------------------------
function Tab:CreateButton(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local primary = o.Primary == true
	local row = sec:_row(o, 120, true)

	local pill = create("Frame", {
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = row.Slot,
	})
	corner(pill, w.T.rControl)
	if primary then
		w:_bind(pill, "BackgroundColor3", "accent")
		pill.BackgroundTransparency = 0
	else
		w:_bind(pill, "BackgroundColor3", "ink")
		w:_bind(pill, "BackgroundTransparency", "fill2A")
		w:_stroke(pill, "ink", "strokeA")
	end
	pad(pill, 0, 14, 0, 14)
	w:_text(pill, o.ButtonText or "Run", "button", primary and "accentInk" or "ink", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28),
	})

	row.Hit.MouseButton1Click:Connect(function()
		row.flash()
		fire(o.Callback)
	end)
	return finish({ Type = "Button" }, row)
end

--// Toggle -------------------------------------------------------------------------------
function Tab:CreateToggle(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local row = sec:_row(o, 70, true)

	local track = create("Frame", {
		Size = UDim2.fromOffset(42, 24), BorderSizePixel = 0, LayoutOrder = 2, Parent = row.Slot,
	})
	corner(track, 100)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(knob, 100)

	local state = o.Default == true
	local function paint(t)
		local T = w.T
		tween(track, {
			BackgroundColor3 = state and T.accent or T.ink,
			BackgroundTransparency = state and 0 or (T.fill3A - 0.05),
		}, t)
		tween(knob, { Position = UDim2.new(0, state and 21 or 3, 0.5, 0) }, t, state and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
	end
	paint(0)
	w:_onTheme(track, function()
		paint(0.3)
	end)

	local obj = { Type = "Toggle" }
	function obj:Set(v, silent)
		state = v == true
		paint(0.22)
		if not silent then
			fire(o.Callback, state)
		end
	end
	function obj:Get()
		return state
	end
	row.Hit.MouseButton1Click:Connect(function()
		obj:Set(not state)
	end)

	w:_flag(o.Flag, obj)
	task.defer(fire, o.Callback, state)
	return finish(obj, row)
end

--// Slider -------------------------------------------------------------------------------
function Tab:CreateSlider(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local min, max = o.Min or 0, o.Max or 100
	local suffix = o.Suffix or ""
	local round, dec = snapper(min, max, o.Increment or 1)

	local row = sec:_row(o, 100)
	local field = create("TextBox", {
		Size = UDim2.fromOffset(72, 24),
		BackgroundTransparency = 1,
		Text = "",
		FontFace = F.mono400,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		ClearTextOnFocus = true,
		LayoutOrder = 2,
		Parent = row.Slot,
	})
	w:_bind(field, "TextColor3", "sub")

	local extra = row.Extra(26)
	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, -3),
		Size = UDim2.new(1, -28, 0, 4),
		BorderSizePixel = 0,
		Parent = extra,
	})
	w:_bind(track, "BackgroundColor3", "ink")
	w:_bind(track, "BackgroundTransparency", "fill3A")
	corner(track, 100)
	local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track })
	w:_bind(fill, "BackgroundColor3", "accent")
	corner(fill, 100)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = track,
	})
	corner(knob, 100)

	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 6, Parent = extra,
	})

	local value = round(o.Default or min)
	local function show()
		if not field:IsFocused() then
			field.Text = string.format("%." .. dec .. "f", value) .. suffix
		end
	end
	local function place(t)
		local a = (max == min) and 0 or (value - min) / (max - min)
		tween(fill, { Size = UDim2.fromScale(a, 1) }, t or 0.12)
		tween(knob, { Position = UDim2.fromScale(a, 0.5) }, t or 0.12)
		show()
	end
	place(0)

	local dragging = false
	local function fromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local nv = round(min + (max - min) * a)
		if nv ~= value then
			value = nv
			place()
			fire(o.Callback, value)
		end
	end
	hit.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			tween(knob, { Size = UDim2.fromOffset(20, 16) }, 0.15, Enum.EasingStyle.Back)
			fromX(input.Position.X)
		end
	end)
	hit.MouseEnter:Connect(function()
		if not dragging then
			tween(knob, { Size = UDim2.fromOffset(16, 16) }, 0.15)
		end
	end)
	hit.MouseLeave:Connect(function()
		if not dragging then
			tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.15)
		end
	end)
	w:_connect(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then
			fromX(input.Position.X)
		end
	end)
	w:_connect(UserInputService.InputEnded, function(input)
		if dragging and isPress(input) then
			dragging = false
			tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.2, Enum.EasingStyle.Back)
		end
	end)

	field.Focused:Connect(function()
		tween(field, { TextColor3 = w.T.ink }, 0.15)
	end)
	field.FocusLost:Connect(function()
		tween(field, { TextColor3 = w.T.sub }, 0.15)
		local typed = tonumber((string.gsub(field.Text, "[^%d%.%-]", "")))
		if typed then
			value = round(typed)
			fire(o.Callback, value)
		end
		place(0.12)
	end)

	local obj = { Type = "Slider" }
	function obj:Set(v, silent)
		value = round(v)
		place()
		if not silent then
			fire(o.Callback, value)
		end
	end
	function obj:Get()
		return value
	end

	w:_flag(o.Flag, obj)
	task.defer(fire, o.Callback, value)
	return finish(obj, row)
end

--// Stepper ------------------------------------------------------------------------------
function Tab:CreateStepper(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local min, max = o.Min or 0, o.Max or 100
	local step = o.Step or 1
	local round, dec = snapper(min, max, step)

	local row = sec:_row(o, 140)
	local seg = create("Frame", {
		Size = UDim2.fromOffset(104, 30), BorderSizePixel = 0, LayoutOrder = 2, Parent = row.Slot,
	})
	w:_bind(seg, "BackgroundColor3", "ink")
	w:_bind(seg, "BackgroundTransparency", "fill2A")
	corner(seg, w.T.rControl)
	w:_stroke(seg)

	local function mkButton(isPlus, side)
		local b = create("TextButton", {
			AnchorPoint = Vector2.new(side, 0),
			Position = UDim2.new(side, 0, 0, 0),
			Size = UDim2.new(0, 32, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = seg,
		})
		local imgs = {}
		local function add(name, rot)
			local i = makeIcon(name, 14, b)
			if i then
				i.AnchorPoint = Vector2.new(0.5, 0.5)
				i.Position = UDim2.fromScale(0.5, 0.5)
				i.Rotation = rot or 0
				w:_bind(i, "ImageColor3", "sub")
				table.insert(imgs, i)
			end
			return i
		end
		if isPlus then
			if not (iconSpec("plus") and add("plus")) then
				add("minus", 0)
				add("minus", 90)
			end
		else
			add("minus", 0)
		end
		b.MouseEnter:Connect(function()
			for _, i in ipairs(imgs) do
				tween(i, { ImageColor3 = w.T.ink }, 0.15)
			end
		end)
		b.MouseLeave:Connect(function()
			for _, i in ipairs(imgs) do
				tween(i, { ImageColor3 = w.T.sub }, 0.15)
			end
		end)
		return b
	end
	local minus, plus = mkButton(false, 0), mkButton(true, 1)
	local label = w:_text(seg, "", "mono", "ink", {
		Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -64, 1, 0), TextXAlignment = Enum.TextXAlignment.Center,
	})

	local value = round(o.Default or min)
	local function render()
		label.Text = string.format("%." .. dec .. "f", value)
	end
	render()

	local obj = { Type = "Stepper" }
	function obj:Set(v, silent)
		value = round(v)
		render()
		if not silent then
			fire(o.Callback, value)
		end
	end
	function obj:Get()
		return value
	end
	minus.MouseButton1Click:Connect(function()
		obj:Set(value - step)
	end)
	plus.MouseButton1Click:Connect(function()
		obj:Set(value + step)
	end)

	w:_flag(o.Flag, obj)
	task.defer(fire, o.Callback, value)
	return finish(obj, row)
end

--// Progress -----------------------------------------------------------------------------
function Tab:CreateProgress(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local max = o.Max or 100

	local row = sec:_row(o, 80)
	local pct = w:_text(row.Slot, "", "mono", "sub", {
		Size = UDim2.fromOffset(60, 24), TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 2,
	})
	local extra = row.Extra(22)
	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, -4),
		Size = UDim2.new(1, -28, 0, 4),
		BorderSizePixel = 0,
		Parent = extra,
	})
	w:_bind(track, "BackgroundColor3", "ink")
	w:_bind(track, "BackgroundTransparency", "fill3A")
	corner(track, 100)
	local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track })
	w:_bind(fill, "BackgroundColor3", "accent")
	corner(fill, 100)

	local value = 0
	local obj = { Type = "Progress" }
	function obj:Set(v)
		value = math.clamp(v, 0, max)
		local a = max == 0 and 0 or value / max
		tween(fill, { Size = UDim2.fromScale(a, 1) }, 0.4)
		pct.Text = string.format("%d%%", math.floor(a * 100 + 0.5))
	end
	function obj:Get()
		return value
	end
	obj:Set(o.Default or 0)
	return finish(obj, row)
end

--// Input --------------------------------------------------------------------------------
function Tab:CreateInput(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local row = sec:_row(o, 190)

	local box = create("TextBox", {
		Size = UDim2.fromOffset(160, 30),
		BorderSizePixel = 0,
		Text = o.Default or "",
		PlaceholderText = o.Placeholder or "Type here...",
		ClearTextOnFocus = o.ClearOnFocus == true,
		ClipsDescendants = true,
		FontFace = F.text500,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
		Parent = row.Slot,
	})
	w:_bind(box, "BackgroundColor3", "ink")
	w:_bind(box, "BackgroundTransparency", "fill2A")
	w:_bind(box, "TextColor3", "ink")
	w:_bind(box, "PlaceholderColor3", "faint")
	corner(box, w.T.rControl)
	pad(box, 0, 10, 0, 10)
	local stroke = w:_stroke(box)

	if o.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local t = (box.Text:gsub("[^%d%.%-]", ""))
			if t ~= box.Text then
				box.Text = t
			end
		end)
	end
	box.Focused:Connect(function()
		tween(stroke, { Color = w.T.accent, Transparency = 0.2 }, 0.2)
	end)
	box.FocusLost:Connect(function()
		tween(stroke, { Color = w.T.ink, Transparency = w.T.strokeA }, 0.2)
		fire(o.Callback, box.Text)
		if o.ClearAfterSubmit then
			box.Text = ""
		end
	end)

	local obj = { Type = "Input" }
	function obj:Set(t, silent)
		box.Text = tostring(t)
		if not silent then
			fire(o.Callback, box.Text)
		end
	end
	function obj:Get()
		return box.Text
	end
	w:_flag(o.Flag, obj)
	return finish(obj, row)
end

--// Dropdown -----------------------------------------------------------------------------
function Tab:CreateDropdown(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local multi = o.Multi == true

	local function normalize(l)
		local t = {}
		for _, v in ipairs(l or {}) do
			table.insert(t, tostring(v))
		end
		return t
	end
	local options = normalize(o.Options)

	local searchOn = o.Search
	if searchOn == nil then
		searchOn = #options > 7
	end
	local topPad = searchOn and 36 or 0
	local query = ""

	local row = sec:_row(o, 230, true)
	local value = w:_text(row.Slot, "", "body", "sub", {
		Size = UDim2.fromOffset(150, 44), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2,
	})
	local arrowHost = create("Frame", { Size = UDim2.fromOffset(14, 44), BackgroundTransparency = 1, LayoutOrder = 3, Parent = row.Slot })
	local arrow = w:_chevron(arrowHost, "faint", 0)
	arrow.Position = UDim2.fromScale(0.5, 0.5)

	local extra = row.Extra(0)
	local lst = create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, topPad),
		Size = UDim2.new(1, -20, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = extra,
	})
	w:_bind(lst, "ScrollBarImageColor3", "accent")
	list(lst, "y", 3)

	local searchBox
	if searchOn then
		local sf = create("Frame", {
			Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 28), BorderSizePixel = 0, Parent = extra,
		})
		w:_bind(sf, "BackgroundColor3", "ink")
		w:_bind(sf, "BackgroundTransparency", "fill2A")
		corner(sf, w.T.rControl)
		local sstroke = w:_stroke(sf)
		local si = makeIcon("search", 14, sf)
		local textX = 12
		if si then
			si.AnchorPoint = Vector2.new(0, 0.5)
			si.Position = UDim2.new(0, 10, 0.5, 0)
			w:_bind(si, "ImageColor3", "sub")
			textX = 32
		end
		searchBox = create("TextBox", {
			Position = UDim2.fromOffset(textX, 0),
			Size = UDim2.new(1, -(textX + 8), 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search...",
			ClearTextOnFocus = false,
			FontFace = F.text500,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = sf,
		})
		w:_bind(searchBox, "TextColor3", "ink")
		w:_bind(searchBox, "PlaceholderColor3", "faint")
		searchBox.Focused:Connect(function()
			tween(sstroke, { Color = w.T.accent, Transparency = 0.2 }, 0.2)
		end)
		searchBox.FocusLost:Connect(function()
			tween(sstroke, { Color = w.T.ink, Transparency = w.T.strokeA }, 0.2)
		end)
	end

	local selected = {}
	local buttons = {}
	local open = false

	local function matches(opt)
		return query == "" or string.find(string.lower(opt), query, 1, true) ~= nil
	end
	local function listH()
		local n = 0
		for _, opt in ipairs(options) do
			if matches(opt) then
				n = n + 1
			end
		end
		return math.min(n * 33, 165)
	end
	local function renderValue()
		local arr = {}
		for _, opt in ipairs(options) do
			if selected[opt] then
				table.insert(arr, opt)
			end
		end
		if multi then
			value.Text = #arr == 0 and "None" or table.concat(arr, ", ")
		else
			value.Text = arr[1] or "None"
		end
		return arr
	end
	local function renderButtons(t)
		for opt, b in pairs(buttons) do
			local on = selected[opt] == true
			tween(b, {
				TextColor3 = on and w.T.accent or w.T.sub,
				BackgroundTransparency = on and w.T.fill2A or 1,
			}, t)
		end
	end
	w:_onTheme(extra, function()
		renderButtons(0.3)
	end)

	local function applyFilter()
		for opt, b in pairs(buttons) do
			b.Visible = matches(opt)
		end
		lst.Size = UDim2.new(1, -20, 0, listH())
	end
	local function setOpen(v)
		open = v
		lst.Size = UDim2.new(1, -20, 0, listH())
		tween(extra, { Size = UDim2.new(1, 0, 0, v and (topPad + listH() + 12) or 0) }, 0.28)
		tween(arrow, { Rotation = v and 180 or 0 }, 0.28)
	end
	local function emit()
		local arr = renderValue()
		fire(o.Callback, multi and arr or arr[1])
	end
	local function toggleOption(opt)
		if multi then
			selected[opt] = (not selected[opt]) or nil
		else
			selected = { [opt] = true }
			setOpen(false)
		end
		renderValue()
		renderButtons(0.15)
		emit()
	end
	local function build()
		for _, b in pairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 30),
				Text = opt,
				FontFace = F.text500,
				TextSize = 13,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = i,
				Parent = lst,
			})
			w:_bind(b, "BackgroundColor3", "ink")
			b.BackgroundTransparency = 1
			corner(b, w.T.rSmall + 2)
			pad(b, 0, 8, 0, 12)
			buttons[opt] = b
			b.MouseButton1Click:Connect(function()
				toggleOption(opt)
			end)
		end
		applyFilter()
		renderButtons(0)
	end
	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			query = string.lower(searchBox.Text)
			applyFilter()
			if open then
				setOpen(true)
			end
		end)
	end

	if multi then
		if type(o.Default) == "table" then
			for _, d in ipairs(o.Default) do
				selected[tostring(d)] = true
			end
		end
	elseif o.Default ~= nil then
		selected[tostring(o.Default)] = true
	end
	build()
	renderValue()
	row.Hit.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)

	local obj = { Type = "Dropdown" }
	function obj:Get()
		local arr = renderValue()
		return multi and arr or arr[1]
	end
	function obj:Set(v, silent)
		selected = {}
		if multi then
			for _, d in ipairs(type(v) == "table" and v or {}) do
				if table.find(options, tostring(d)) then
					selected[tostring(d)] = true
				end
			end
		elseif v ~= nil and table.find(options, tostring(v)) then
			selected[tostring(v)] = true
		end
		renderValue()
		renderButtons(0.15)
		if not silent then
			emit()
		end
	end
	function obj:Refresh(newOptions, keepSelection)
		options = normalize(newOptions)
		local kept = {}
		if keepSelection then
			for opt in pairs(selected) do
				if table.find(options, opt) then
					kept[opt] = true
				end
			end
		end
		selected = kept
		build()
		renderValue()
		if open then
			setOpen(true)
		end
	end

	w:_flag(o.Flag, obj)
	if next(selected) ~= nil then
		task.defer(function()
			local arr = renderValue()
			fire(o.Callback, multi and arr or arr[1])
		end)
	end
	return finish(obj, row)
end

--// Keybind ------------------------------------------------------------------------------
function Tab:CreateKeybind(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local row = sec:_row(o, 130, true)

	local chip = create("TextButton", {
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		FontFace = F.mono400,
		TextSize = 12,
		LayoutOrder = 2,
		Parent = row.Slot,
	})
	w:_bind(chip, "BackgroundColor3", "ink")
	w:_bind(chip, "BackgroundTransparency", "fill2A")
	w:_bind(chip, "TextColor3", "ink")
	corner(chip, 8)
	pad(chip, 0, 10, 0, 10)
	w:_stroke(chip)

	local key = o.Default or Enum.KeyCode.Unknown
	local listening = false
	local function show()
		chip.Text = KEYNAMES[key.Name] or key.Name
	end
	show()

	local function begin()
		listening = true
		chip.Text = "..."
	end
	chip.MouseButton1Click:Connect(begin)
	row.Hit.MouseButton1Click:Connect(begin)

	w:_connect(UserInputService.InputBegan, function(input, gp)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				key = input.KeyCode == Enum.KeyCode.Escape and Enum.KeyCode.Unknown or input.KeyCode
				show()
				fire(o.Changed, key)
			end
		elseif not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
			fire(o.Callback, key)
		end
	end)

	local obj = { Type = "Keybind" }
	function obj:Get()
		return key
	end
	function obj:Set(k, silent)
		key = k or Enum.KeyCode.Unknown
		show()
		if not silent then
			fire(o.Changed, key)
		end
	end
	w:_flag(o.Flag, obj)
	return finish(obj, row)
end

--// Color Picker -------------------------------------------------------------------------
function Tab:CreateColorPicker(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local color = o.Default or Color3.fromRGB(255, 255, 255)
	local h, s, v = color:ToHSV()

	local row = sec:_row(o, 100, true)
	local swatch = create("Frame", {
		Size = UDim2.fromOffset(36, 20), BorderSizePixel = 0, LayoutOrder = 2, Parent = row.Slot,
	})
	corner(swatch, 6)
	w:_stroke(swatch)

	local extra = row.Extra(0)
	local svBox = create("Frame", {
		Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 0, 100), BorderSizePixel = 0, Parent = extra,
	})
	corner(svBox, 10)
	local white = create("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = svBox,
	})
	corner(white, 10)
	create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = create("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = svBox,
	})
	corner(black, 10)
	create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	local svKnob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, ZIndex = 2, Parent = svBox,
	})
	corner(svKnob, 100)
	create("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0), Parent = svKnob })
	local svHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = svBox,
	})

	local hueBar = create("Frame", {
		Position = UDim2.fromOffset(14, 114), Size = UDim2.new(1, -28, 0, 12), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, Parent = extra,
	})
	corner(hueBar, 100)
	local kps = {}
	for i = 0, 6 do
		table.insert(kps, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1)))
	end
	create("UIGradient", { Color = ColorSequence.new(kps), Parent = hueBar })
	local hueKnob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8, 18), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, ZIndex = 2, Parent = hueBar,
	})
	corner(hueKnob, 4)
	create("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0), Parent = hueKnob })
	local hueHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = hueBar,
	})

	local function paint()
		swatch.BackgroundColor3 = color
		svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svKnob.Position = UDim2.fromScale(s, 1 - v)
		hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
	end
	paint()

	local mode
	local function update(pos)
		if mode == "sv" then
			s = math.clamp((pos.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
			v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
		elseif mode == "hue" then
			h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 0.999)
		end
		color = Color3.fromHSV(h, s, v)
		paint()
		fire(o.Callback, color)
	end
	svHit.InputBegan:Connect(function(input)
		if isPress(input) then
			mode = "sv"
			update(input.Position)
		end
	end)
	hueHit.InputBegan:Connect(function(input)
		if isPress(input) then
			mode = "hue"
			update(input.Position)
		end
	end)
	w:_connect(UserInputService.InputChanged, function(input)
		if mode and isMove(input) then
			update(input.Position)
		end
	end)
	w:_connect(UserInputService.InputEnded, function(input)
		if mode and isPress(input) then
			mode = nil
		end
	end)

	local open = false
	row.Hit.MouseButton1Click:Connect(function()
		open = not open
		tween(extra, { Size = UDim2.new(1, 0, 0, open and 140 or 0) }, 0.28)
	end)

	local obj = { Type = "ColorPicker" }
	function obj:Get()
		return color
	end
	function obj:Set(c, silent)
		color = c
		h, s, v = c:ToHSV()
		paint()
		if not silent then
			fire(o.Callback, color)
		end
	end
	w:_flag(o.Flag, obj)
	task.defer(fire, o.Callback, color)
	return finish(obj, row)
end

--// Icon grid ------------------------------------------------------------------------------
-- A grid of icon tiles. Hover shows the name in the row title, click calls Callback(name).
function Tab:CreateIconGrid(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local row = sec:_row({ Name = o.Name or "Icons", Description = o.Description }, 0)
	local title = o.Name or "Icons"

	local grid = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = row.Row,
	})
	pad(grid, 2, 12, 12, 14)
	create("UIGridLayout", {
		CellSize = UDim2.fromOffset(44, 44),
		CellPadding = UDim2.fromOffset(6, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})

	local names = o.Icons or Aurora:IconNames()
	local count = 0
	for i, name in ipairs(names) do
		local tile = create("TextButton", {
			Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i, Parent = grid,
		})
		w:_bind(tile, "BackgroundColor3", "ink")
		w:_bind(tile, "BackgroundTransparency", "fill2A")
		corner(tile, w.T.rControl)
		local ic = makeIcon(name, 20, tile)
		if ic then
			count = count + 1
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			w:_bind(ic, "ImageColor3", "sub")
			tile.MouseEnter:Connect(function()
				tween(ic, { ImageColor3 = w.T.accent }, 0.12)
				row.Label.Text = name
			end)
			tile.MouseLeave:Connect(function()
				tween(ic, { ImageColor3 = w.T.sub }, 0.12)
				row.Label.Text = title
			end)
			tile.MouseButton1Click:Connect(function()
				fire(o.Callback, name)
			end)
		else
			tile:Destroy()
		end
	end
	return finish({ Type = "IconGrid", Count = count }, row)
end

--// Players ------------------------------------------------------------------------------
function Tab:CreatePlayerCard(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local row = sec:_row({ Name = "No player", Description = " " }, 0)
	row.Pad.PaddingLeft = UDim.new(0, 70)
	row.Pad.PaddingTop = UDim.new(0, 15)
	row.Pad.PaddingBottom = UDim.new(0, 15)

	local avatar = create("ImageLabel", {
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.fromOffset(46, 46),
		BorderSizePixel = 0,
		Image = "",
		ZIndex = 2,
		Parent = row.Head,
	})
	w:_bind(avatar, "BackgroundColor3", "ink")
	w:_bind(avatar, "BackgroundTransparency", "fill3A")
	corner(avatar, 100)

	local current
	local obj = { Type = "PlayerCard" }
	function obj:SetPlayer(plr)
		current = plr
		if not plr then
			row.Label.Text = "No player"
			row.Desc.Text = " "
			avatar.Image = ""
			return
		end
		row.Label.Text = plr.DisplayName
		row.Desc.Text = string.format("@%s  |  ID %d  |  %d days old", plr.Name, plr.UserId, plr.AccountAge)
		task.spawn(function()
			local ok, img = pcall(
				Players.GetUserThumbnailAsync, Players, plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100
			)
			if ok and avatar.Parent and current == plr then
				avatar.Image = img
			end
		end)
	end
	function obj:Get()
		return current
	end
	obj:SetPlayer(o.Player)
	return finish(obj, row)
end

function Tab:CreatePlayerDropdown(o)
	local sec = self:_sec()
	local w = sec.Window
	o = o or {}
	local function names()
		local t = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if o.IncludeLocalPlayer ~= false or p ~= Players.LocalPlayer then
				table.insert(t, p.Name)
			end
		end
		table.sort(t)
		return t
	end

	local dd = sec:CreateDropdown({
		Name = o.Name or "Player",
		Description = o.Description,
		Icon = o.Icon,
		Options = names(),
		Flag = o.Flag,
		Callback = function(n)
			fire(o.Callback, n and Players:FindFirstChild(n) or nil)
		end,
	})
	local function refresh()
		dd:Refresh(names(), true)
	end
	w:_connect(Players.PlayerAdded, function()
		task.delay(0.1, refresh)
	end)
	w:_connect(Players.PlayerRemoving, function()
		task.delay(0.2, refresh)
	end)
	function dd:GetPlayer()
		local n = dd:Get()
		return n and Players:FindFirstChild(n) or nil
	end
	return dd
end

--// Ready-made settings tab ------------------------------------------------------------------
local function sortedKeys(t)
	local out = {}
	for k in pairs(t) do
		table.insert(out, k)
	end
	table.sort(out)
	return out
end

function Window:CreateSettingsTab(name, icon)
	if icon == nil then
		icon = "misc"
	end
	local tab = self:CreateTab(name or "Settings", icon, "Scheme, colors and interface")

	local look = tab:CreateSection("Appearance", "Changes apply instantly.")
	local accentDD, customPicker
	look:CreateDropdown({
		Name = "Theme",
		Description = "Colors and surfaces together",
		Options = sortedKeys(Aurora.Themes),
		Default = Aurora.Themes[self.ThemeName] and self.ThemeName or nil,
		Callback = function(n)
			if n and n ~= self.ThemeName then
				self:SetTheme(n)
				if customPicker then
					customPicker:Set(self.State.accent, true)
				end
				if accentDD then
					accentDD:Set(nil, true)
				end
			end
		end,
	})
	local current
	for k, c in pairs(Aurora.Accents) do
		if c == self.State.accent then
			current = k
		end
	end
	accentDD = look:CreateDropdown({
		Name = "Accent",
		Description = "Pick a preset color",
		Options = sortedKeys(Aurora.Accents),
		Default = current,
		Callback = function(n)
			local c = n and Aurora.Accents[n]
			if c and c ~= self.State.accent then
				self:SetAccent(c)
			end
		end,
	})
	customPicker = look:CreateColorPicker({
		Name = "Custom accent",
		Description = "Any color you like",
		Default = self.State.accent,
		Callback = function(c)
			if c ~= self.State.accent then
				self:SetAccent(c)
			end
		end,
	})
	look:CreateSlider({
		Name = "Glass",
		Description = "Clear at 0, tinted at 100",
		Min = 0,
		Max = 100,
		Default = math.floor(self.State.glass * 100 + 0.5),
		Suffix = "%",
		Callback = function(v)
			self:SetGlass(v / 100)
		end,
	})

	local ui = tab:CreateSection("Interface")
	ui:CreateKeybind({
		Name = "Toggle key",
		Description = "Shows and hides the window",
		Default = self._toggleKey,
		Changed = function(k)
			self:SetToggleKey(k)
		end,
	})
	ui:CreateButton({
		Name = "Destroy UI",
		Description = "Removes the window completely",
		ButtonText = "Destroy",
		Callback = function()
			self:Destroy()
		end,
	})
	return tab
end

--// Ready-made config tab -------------------------------------------------------------------
function Window:CreateConfigTab(name, icon)
	local tab = self:CreateTab(name or "Configs", icon, "Save and load your settings")
	if not self:CanSaveFiles() then
		tab:CreateParagraph({
			Title = "Saving unavailable",
			Content = "This environment can't write files. Use Window:GetConfig() and LoadConfig() to store settings yourself.",
		})
		return tab
	end

	local cfgName = "default"
	local selected
	local save = tab:CreateSection("Save")
	save:CreateInput({
		Name = "Config name",
		Default = "default",
		Placeholder = "name",
		Callback = function(t)
			if t ~= "" then
				cfgName = t
			end
		end,
	})
	local dd
	save:CreateButton({
		Name = "Save config",
		Description = "Writes every flagged value to a file",
		ButtonText = "Save",
		Primary = true,
		Callback = function()
			local ok, err = self:SaveConfig(cfgName)
			self:Notify({
				Title = ok and "Config saved" or "Save failed",
				Content = ok and cfgName or tostring(err),
			})
			if ok and dd then
				dd:Refresh(self:ListConfigs(), true)
			end
		end,
	})

	local load = tab:CreateSection("Load")
	dd = load:CreateDropdown({
		Name = "Saved configs",
		Options = self:ListConfigs(),
		Callback = function(n)
			selected = n
		end,
	})
	load:CreateButton({
		Name = "Load selected",
		ButtonText = "Load",
		Callback = function()
			if not selected then
				self:Notify({ Title = "Pick a config first" })
				return
			end
			local ok, err = self:LoadConfigFile(selected)
			self:Notify({
				Title = ok and "Config loaded" or "Load failed",
				Content = ok and selected or tostring(err),
			})
		end,
	})
	load:CreateButton({
		Name = "Refresh list",
		ButtonText = "Refresh",
		Callback = function()
			dd:Refresh(self:ListConfigs(), true)
		end,
	})
	return tab
end

return Aurora
