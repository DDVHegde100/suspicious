--[[
	UITheme — centralized color palette and typography for all Suspicious UI.
]]

local Palette = require(script.Parent.Parent.Map.ColorPalette)

local Theme = {}

Theme.Colors = {
	Background = Palette.Slate900,
	BackgroundLight = Palette.Slate800,
	Surface = Palette.Slate700,
	SurfaceHover = Color3.fromRGB(50, 58, 78),
	Primary = Palette.Amber,
	PrimaryDark = Color3.fromRGB(200, 130, 30),
	Accent = Palette.Teal,
	Success = Color3.fromRGB(72, 200, 120),
	Danger = Color3.fromRGB(235, 85, 85),
	Warning = Palette.AmberSoft,
	Text = Color3.fromRGB(240, 242, 248),
	TextMuted = Palette.Slate300,
	TextDark = Palette.Slate900,
	Agent = Color3.fromRGB(220, 90, 90),
	Civilian = Palette.Teal,
	Border = Color3.fromRGB(55, 65, 88),
}

Theme.RarityColors = {
	Common = Color3.fromRGB(180, 185, 195),
	Uncommon = Color3.fromRGB(80, 200, 100),
	Rare = Color3.fromRGB(80, 140, 255),
	Epic = Color3.fromRGB(180, 90, 255),
	Legendary = Palette.Amber,
}

Theme.Fonts = {
	Title = Enum.Font.GothamBlack,
	Heading = Enum.Font.GothamBold,
	Body = Enum.Font.GothamMedium,
	Caption = Enum.Font.Gotham,
}

Theme.Sizes = {
	CornerRadius = UDim.new(0, 12),
	Padding = UDim.new(0, 14),
	HeaderHeight = 52,
}

return Theme
