--[[
	MonetizationService — cosmetic-only purchases and gamepass validation.
	No gameplay advantages are ever granted.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local InsertService = game:GetService("InsertService")

local CosmeticConfig = require(game.ReplicatedStorage.Shared.Config.CosmeticConfig)
local MeshLibrary = require(game.ReplicatedStorage.Shared.Map.MeshLibrary)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local MonetizationService = {
	Name = "MonetizationService",
	Dependencies = { "DataService" },
	_gamepassCache = {},
}

--- Checks if a player owns a gamepass.
--- @param player Player
--- @param gamepassId number
--- @return boolean
function MonetizationService:OwnsGamepass(player: Player, gamepassId: number): boolean
	if gamepassId == 0 then
		return false
	end
	local cacheKey = player.UserId .. "_" .. gamepassId
	if self._gamepassCache[cacheKey] ~= nil then
		return self._gamepassCache[cacheKey]
	end
	local success, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamepassId)
	end)
	self._gamepassCache[cacheKey] = success and owns
	return self._gamepassCache[cacheKey]
end

--- Purchases a cosmetic item with coins (not Robux).
--- @param player Player
--- @param cosmeticId string
--- @return boolean
function MonetizationService:PurchaseWithCoins(player: Player, cosmeticId: string): boolean
	local item = CosmeticConfig.getById(cosmeticId)
	if not item or not item.Price then
		return false
	end

	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(player.UserId)
	if not profile then
		return false
	end

	if table.find(profile.OwnedCosmetics, cosmeticId) then
		return false
	end
	if profile.Coins < item.Price then
		return false
	end

	profile.Coins -= item.Price
	table.insert(profile.OwnedCosmetics, cosmeticId)
	RemoteRegistry.fireClient("ProfileUpdated", player, profile)
	return true
end

--- Equips a cosmetic item (must be owned or from battle pass).
--- @param player Player
--- @param cosmeticId string
--- @return boolean
function MonetizationService:EquipCosmetic(player: Player, cosmeticId: string): boolean
	local item = CosmeticConfig.getById(cosmeticId)
	if not item then
		return false
	end

	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(player.UserId)
	if not profile then
		return false
	end

	if not table.find(profile.OwnedCosmetics, cosmeticId) then
		-- Check battle pass unlock
		if item.BattlePassTier and profile.SeasonProgress.Tier >= item.BattlePassTier then
			table.insert(profile.OwnedCosmetics, cosmeticId)
		else
			return false
		end
	end

	profile.EquippedCosmetics[item.Category] = cosmeticId
	RemoteRegistry.fireClient("ProfileUpdated", player, profile)
	self:_applyCosmetic(player, item)
	return true
end

function MonetizationService:_applyCosmetic(player: Player, item: { any })
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local assetId = item.AssetId or MeshLibrary.Cosmetics[item.Id]
	if not assetId or assetId == 0 then
		return
	end

	local categoryFolder = character:FindFirstChild("Cosmetics") or Instance.new("Folder")
	categoryFolder.Name = "Cosmetics"
	categoryFolder.Parent = character

	for _, child in categoryFolder:GetChildren() do
		if child:GetAttribute("Category") == item.Category then
			child:Destroy()
		end
	end

	local accessory = MeshLibrary.tryLoadModel(assetId)
	if not accessory then
		return
	end

	if accessory:IsA("Accessory") then
		humanoid:AddAccessory(accessory)
	elseif accessory:IsA("Model") then
		accessory:SetAttribute("Category", item.Category)
		for _, part in accessory:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = false
				part.CanCollide = false
			end
		end
		accessory.Parent = categoryFolder
		local handle = accessory:FindFirstChild("Handle") or accessory.PrimaryPart
		if handle and character:FindFirstChild("Head") then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = character.Head
			weld.Part1 = handle
			weld.Parent = handle
		end
	end
end

--- Processes gamepass benefits on join (cosmetic only).
--- @param player Player
function MonetizationService:ProcessGamepasses(player: Player)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(player.UserId)
	if not profile then
		return
	end

	for _, gamepass in CosmeticConfig.Gamepasses do
		if gamepass.GamepassId > 0 and self:OwnsGamepass(player, gamepass.GamepassId) then
			if gamepass.Id == "vip_pass" then
				profile.SeasonProgress.Premium = true
			elseif gamepass.Id == "cosmetic_bundle" then
				for _, starterId in { "hat_detective", "emote_suspicious", "backpack_camera" } do
					if not table.find(profile.OwnedCosmetics, starterId) then
						table.insert(profile.OwnedCosmetics, starterId)
					end
				end
			end
		end
	end
end

function MonetizationService:Init()
	RemoteRegistry.onServerEvent("RequestPurchase", function(player, cosmeticId)
		self:PurchaseWithCoins(player, cosmeticId)
	end)

	RemoteRegistry.onServerEvent("RequestEquipCosmetic", function(player, cosmeticId)
		self:EquipCosmetic(player, cosmeticId)
	end)
end

function MonetizationService:Start()
	game.Players.PlayerAdded:Connect(function(player)
		task.wait(2)
		self:ProcessGamepasses(player)
	end)
end

return MonetizationService
