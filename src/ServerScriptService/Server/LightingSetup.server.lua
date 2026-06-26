--[[
	LightingSetup — cinematic golden-hour lighting with modern post-processing.
]]

local Lighting = game:GetService("Lighting")
local Palette = require(game.ReplicatedStorage.Shared.Map.ColorPalette)

local function setup()
	Lighting.Technology = Enum.Technology.Future
	Lighting.ClockTime = 16.25
	Lighting.GeographicLatitude = 38
	Lighting.Brightness = 2.5
	Lighting.ExposureCompensation = 0.15
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.25
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.9
	Lighting.OutdoorAmbient = Color3.fromRGB(130, 135, 155)
	Lighting.Ambient = Color3.fromRGB(55, 60, 75)

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.42
	atmosphere.Offset = 0.15
	atmosphere.Color = Color3.fromRGB(195, 205, 230)
	atmosphere.Decay = Color3.fromRGB(110, 120, 150)
	atmosphere.Glare = 0.15
	atmosphere.Haze = 1.45
	atmosphere.Parent = Lighting

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.55
	bloom.Size = 28
	bloom.Threshold = 1.05
	bloom.Parent = Lighting

	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
	cc.Brightness = 0.04
	cc.Contrast = 0.12
	cc.Saturation = 0.15
	cc.TintColor = Color3.fromRGB(255, 245, 235)
	cc.Parent = Lighting

	local sun = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
	sun.Intensity = 0.12
	sun.Spread = 0.75
	sun.Parent = Lighting

	local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect") or Instance.new("DepthOfFieldEffect")
	dof.FarIntensity = 0.08
	dof.FocusDistance = 120
	dof.InFocusRadius = 45
	dof.NearIntensity = 0.05
	dof.Parent = Lighting

	-- Warm sky tint via Lighting sky if present
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
		sky.SkyboxBk = "rbxassetid://6444884337"
		sky.SkyboxDn = "rbxassetid://6444884785"
		sky.SkyboxFt = "rbxassetid://6444884337"
		sky.SkyboxLf = "rbxassetid://6444884337"
		sky.SkyboxRt = "rbxassetid://6444884337"
		sky.SkyboxUp = "rbxassetid://6444884785"
		sky.StarCount = 0
		sky.SunAngularSize = 18
		sky.Parent = Lighting
	end
end

setup()
print("[LightingSetup] Cinematic lighting configured.")
