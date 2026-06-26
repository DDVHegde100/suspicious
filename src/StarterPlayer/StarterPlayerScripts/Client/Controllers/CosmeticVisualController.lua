--[[
	CosmeticVisualController — applies equipped cosmetic visuals (trails, spawn effects, auras).
	Cosmetic-only — no gameplay impact.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CosmeticConfig = require(ReplicatedStorage.Shared.Config.CosmeticConfig)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local CosmeticVisualController = {
	_activeEffects = {},
}

--- Applies trail cosmetic to character.
--- @param character Model
--- @param cosmeticId string
function CosmeticVisualController:_applyTrail(character: Model, cosmeticId: string)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local existing = root:FindFirstChild("CosmeticTrail")
	if existing then existing:Destroy() end

	local att0 = Instance.new("Attachment")
	att0.Name = "TrailAtt0"
	att0.Position = Vector3.new(0, -1, 0)
	att0.Parent = root

	local att1 = Instance.new("Attachment")
	att1.Name = "TrailAtt1"
	att1.Position = Vector3.new(0, 1, 0)
	att1.Parent = root

	local trail = Instance.new("Trail")
	trail.Name = "CosmeticTrail"
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Lifetime = 0.5
	trail.MinLength = 0.1
	trail.FaceCamera = true
	trail.Parent = root

	if cosmeticId == "trail_smoke" then
		trail.Color = ColorSequence.new(Color3.fromRGB(120, 120, 130))
		trail.Transparency = NumberSequence.new(0.3, 1)
		trail.WidthScale = NumberSequence.new(1, 0)
	elseif cosmeticId == "trail_sparkle" then
		trail.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 100)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 200)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255)),
		})
		trail.Transparency = NumberSequence.new(0.2, 1)
		trail.WidthScale = NumberSequence.new(0.8, 0)
	else
		trail.Color = ColorSequence.new(Color3.fromRGB(200, 200, 210))
		trail.Transparency = NumberSequence.new(0.5, 1)
	end
end

--- Applies spawn effect when character spawns.
--- @param character Model
--- @param cosmeticId string
function CosmeticVisualController:_applySpawnEffect(character: Model, cosmeticId: string)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local particles = Instance.new("ParticleEmitter")
	particles.Name = "SpawnEffect"
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Rate = 0
	particles.Lifetime = NumberRange.new(0.5, 1.2)
	particles.Speed = NumberRange.new(4, 10)
	particles.SpreadAngle = Vector2.new(180, 180)
	particles.Parent = root

	if cosmeticId == "spawn_flash" then
		particles.Color = ColorSequence.new(Color3.fromRGB(255, 220, 100))
		particles.Size = NumberSequence.new(0.5, 0)
	else
		particles.Color = ColorSequence.new(Color3.fromRGB(150, 200, 255))
		particles.Size = NumberSequence.new(0.3, 0)
	end

	particles:Emit(30)
	task.delay(2, function()
		if particles.Parent then
			particles:Destroy()
		end
	end)
end

--- Applies all equipped cosmetics from profile.
--- @param profile table
function CosmeticVisualController:ApplyProfile(profile: { any })
	local player = game.Players.LocalPlayer
	local character = player.Character
	if not character or not profile then return end

	local equipped = profile.EquippedCosmetics or {}
	for category, cosmeticId in equipped do
		local item = CosmeticConfig.getById(cosmeticId)
		if not item then continue end

		if item.Category == "Trail" then
			self:_applyTrail(character, cosmeticId)
		end
	end

	local spawnEffect = equipped.SpawnEffect
	if spawnEffect then
		self:_applySpawnEffect(character, spawnEffect)
	end
end

function CosmeticVisualController:Init() end

function CosmeticVisualController:Start()
	local player = game.Players.LocalPlayer

	player.CharacterAdded:Connect(function(character)
		task.wait(0.3)
		local profile = self._profile
		if profile then
			self:ApplyProfile(profile)
		end
	end)

	RemoteRegistry.get("ProfileUpdated").OnClientEvent:Connect(function(profile)
		self._profile = profile
		self:ApplyProfile(profile)
	end)
end

return CosmeticVisualController
