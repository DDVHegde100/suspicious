--[[
	UITheme — centralized color palette and typography for all Suspicious UI.
]]

local Theme = {}

Theme.Colors = {
	Background = Color3.fromRGB(12, 14, 22),
	BackgroundLight = Color3.fromRGB(22, 26, 38),
	Surface = Color3.fromRGB(30, 34, 50),
	SurfaceHover = Color3.fromRGB(40, 46, 64),
	Primary = Color3.fromRGB(255, 180, 60),
	PrimaryDark = Color3.fromRGB(200, 130, 30),
	Accent = Color3.fromRGB(120, 180, 255),
	Success = Color3.fromRGB(80, 200, 120),
	Danger = Color3.fromRGB(230, 80, 80),
	Warning = Color3.fromRGB(255, 200, 80),
	Text = Color3.fromRGB(240, 242, 248),
	TextMuted = Color3.fromRGB(160, 165, 180),
	TextDark = Color3.fromRGB(20, 22, 30),
	Agent = Color3.fromRGB(200, 80, 80),
	Civilian = Color3.fromRGB(80, 160, 255),
	Border = Color3.fromRGB(55, 60, 80),
}

Theme.RarityColors = {
	Common = Color3.fromRGB(180, 185, 195),
	Uncommon = Color3.fromRGB(80, 200, 100),
	Rare = Color3.fromRGB(80, 140, 255),
	Epic = Color3.fromRGB(180, 90, 255),
	Legendary = Color3.fromRGB(255, 190, 50),
}

Theme.Fonts = {
	Title = Enum.Font.GothamBlack,
	Heading = Enum.Font.GothamBold,
	Body = Enum.Font.GothamMedium,
	Caption = Enum.Font.Gotham,
}

Theme.Sizes = {
	CornerRadius = UDim.new(0, 10),
	Padding = UDim.new(0, 12),
	HeaderHeight = 48,
}

return Theme
