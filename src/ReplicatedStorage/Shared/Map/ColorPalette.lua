--[[
	ColorPalette — unified visual identity for map geometry and UI.
	Modern urban: deep slate base, warm amber accent, cool teal secondary.
]]

local Palette = {}

-- Core brand
Palette.Amber = Color3.fromRGB(245, 166, 35)
Palette.AmberSoft = Color3.fromRGB(255, 196, 90)
Palette.Teal = Color3.fromRGB(56, 189, 175)
Palette.TealDeep = Color3.fromRGB(32, 120, 110)

-- Neutrals
Palette.Slate900 = Color3.fromRGB(15, 18, 28)
Palette.Slate800 = Color3.fromRGB(24, 28, 42)
Palette.Slate700 = Color3.fromRGB(38, 44, 62)
Palette.Slate500 = Color3.fromRGB(90, 98, 118)
Palette.Slate300 = Color3.fromRGB(170, 178, 195)
Palette.Stone = Color3.fromRGB(185, 180, 172)
Palette.Concrete = Color3.fromRGB(145, 148, 158)
Palette.Asphalt = Color3.fromRGB(42, 44, 52)

-- Nature
Palette.Grass = Color3.fromRGB(62, 130, 72)
Palette.GrassDark = Color3.fromRGB(45, 95, 55)
Palette.Wood = Color3.fromRGB(105, 68, 40)
Palette.Water = Color3.fromRGB(48, 130, 185)

-- Accents
Palette.NeonWarm = Color3.fromRGB(255, 220, 160)
Palette.NeonCool = Color3.fromRGB(80, 200, 255)
Palette.Glass = Color3.fromRGB(160, 210, 230)
Palette.Brick = Color3.fromRGB(140, 85, 65)

-- District tints (ground)
Palette.DistrictGround = {
	Plaza = Color3.fromRGB(175, 170, 165),
	Park = Color3.fromRGB(58, 115, 62),
	Library = Color3.fromRGB(150, 135, 115),
	Cafe = Color3.fromRGB(180, 150, 125),
	Museum = Color3.fromRGB(190, 185, 178),
	Market = Color3.fromRGB(195, 165, 95),
	Office = Color3.fromRGB(130, 138, 152),
	Apartment = Color3.fromRGB(160, 145, 135),
	Playground = Color3.fromRGB(100, 155, 195),
	Rooftop = Color3.fromRGB(110, 115, 125),
	Bridge = Color3.fromRGB(135, 140, 150),
	Fountain = Color3.fromRGB(150, 175, 195),
}

return Palette
