--[[
	Cosmetic-only monetization configuration.
	No gameplay advantages — all items are visual only.
]]

local CosmeticConfig = {}

CosmeticConfig.Categories = {
	Hat = "Hat",
	Hairstyle = "Hairstyle",
	Jacket = "Jacket",
	Backpack = "Backpack",
	Emote = "Emote",
	IdleAnimation = "IdleAnimation",
	VictoryPose = "VictoryPose",
	Trail = "Trail",
	ProfileBanner = "ProfileBanner",
	Title = "Title",
	PlayerCard = "PlayerCard",
	SpawnEffect = "SpawnEffect",
	TrophyRoom = "TrophyRoom",
}

CosmeticConfig.Rarities = {
	Common = { Color = Color3.fromRGB(200, 200, 200), Price = 100 },
	Uncommon = { Color = Color3.fromRGB(80, 200, 80), Price = 250 },
	Rare = { Color = Color3.fromRGB(80, 120, 255), Price = 500 },
	Epic = { Color = Color3.fromRGB(180, 80, 255), Price = 1000 },
	Legendary = { Color = Color3.fromRGB(255, 180, 50), Price = 2500 },
}

-- Placeholder asset IDs — replace with real catalog IDs in Studio
CosmeticConfig.Items = {
	-- Hats
	{ Id = "hat_detective", Name = "Detective Cap", Category = "Hat", Rarity = "Common", AssetId = 607702162, Price = 100 },
	{ Id = "hat_fedora", Name = "Shadow Fedora", Category = "Hat", Rarity = "Rare", AssetId = 15180682, Price = 500 },
	{ Id = "hat_crown", Name = "MVP Crown", Category = "Hat", Rarity = "Legendary", AssetId = 1363026494, Price = 2500 },

	-- Hairstyles
	{ Id = "hair_slick", Name = "Slick Back", Category = "Hairstyle", Rarity = "Common", AssetId = 48474313, Price = 150 },
	{ Id = "hair_neon", Name = "Neon Spikes", Category = "Hairstyle", Rarity = "Epic", AssetId = 451221329, Price = 1000 },

	-- Jackets
	{ Id = "jacket_trench", Name = "Trench Coat", Category = "Jacket", Rarity = "Uncommon", AssetId = 0, Price = 250 },
	{ Id = "jacket_agent", Name = "Agent Overcoat", Category = "Jacket", Rarity = "Rare", AssetId = 0, Price = 500 },

	-- Backpacks
	{ Id = "backpack_camera", Name = "Camera Bag", Category = "Backpack", Rarity = "Common", AssetId = 1180433869, Price = 100 },
	{ Id = "backpack_briefcase", Name = "Briefcase", Category = "Backpack", Rarity = "Uncommon", AssetId = 0, Price = 250 },

	-- Emotes
	{ Id = "emote_suspicious", Name = "Suspicious Look", Category = "Emote", Rarity = "Common", AssetId = 0, Price = 100 },
	{ Id = "emote_point", Name = "Accuse!", Category = "Emote", Rarity = "Uncommon", AssetId = 0, Price = 200 },

	-- Trails
	{ Id = "trail_smoke", Name = "Smoke Trail", Category = "Trail", Rarity = "Rare", AssetId = 0, Price = 600 },
	{ Id = "trail_sparkle", Name = "Sparkle Trail", Category = "Trail", Rarity = "Epic", AssetId = 0, Price = 1200 },

	-- Spawn Effects
	{ Id = "spawn_flash", Name = "Flash Entrance", Category = "SpawnEffect", Rarity = "Rare", AssetId = 0, Price = 500 },
	{ Id = "spawn_portal", Name = "Portal Arrival", Category = "SpawnEffect", Rarity = "Epic", AssetId = 0, Price = 1200 },

	-- Victory Poses
	{ Id = "pose_lean", Name = "Cool Lean", Category = "VictoryPose", Rarity = "Uncommon", AssetId = 0, Price = 300 },
	{ Id = "pose_bow", Name = "Dramatic Bow", Category = "VictoryPose", Rarity = "Rare", AssetId = 0, Price = 600 },

	-- Profile Banners
	{ Id = "banner_city", Name = "City Skyline", Category = "ProfileBanner", Rarity = "Common", AssetId = 0, Price = 150 },
	{ Id = "banner_neon", Name = "Neon Nights", Category = "ProfileBanner", Rarity = "Epic", AssetId = 0, Price = 900 },

	-- Player Cards
	{ Id = "card_gold", Name = "Gold Card", Category = "PlayerCard", Rarity = "Legendary", AssetId = 0, Price = 2000 },
	{ Id = "card_silver", Name = "Silver Card", Category = "PlayerCard", Rarity = "Rare", AssetId = 0, Price = 450 },

	-- Idle Animations
	{ Id = "idle_checkwatch", Name = "Check Watch", Category = "IdleAnimation", Rarity = "Uncommon", AssetId = 0, Price = 200 },
	{ Id = "idle_lookaround", Name = "Look Around", Category = "IdleAnimation", Rarity = "Common", AssetId = 0, Price = 100 },

	-- Trophy Room
	{ Id = "trophy_glass_case", Name = "Glass Trophy Case", Category = "TrophyRoom", Rarity = "Epic", AssetId = 0, Price = 800 },
	{ Id = "trophy_pedestal", Name = "Golden Pedestal", Category = "TrophyRoom", Rarity = "Rare", AssetId = 0, Price = 550 },

	-- Titles (cosmetic display)
	{ Id = "title_suspicious", Name = "Title: Suspicious", Category = "Title", Rarity = "Uncommon", AssetId = 0, Price = 350 },
	{ Id = "title_innocent", Name = "Title: Innocent", Category = "Title", Rarity = "Common", AssetId = 0, Price = 150 },

	-- Seasonal (Battle Pass)
	{ Id = "season1_banner", Name = "Spring Banner", Category = "ProfileBanner", Rarity = "Epic", Season = "Season1_Spring", BattlePassTier = 10 },
	{ Id = "season1_pose", Name = "Victory Lean", Category = "VictoryPose", Rarity = "Legendary", Season = "Season1_Spring", BattlePassTier = 50 },
}

CosmeticConfig.Gamepasses = {
	{
		Id = "vip_pass",
		Name = "VIP Pass",
		Description = "Extra emote slots, exclusive lobby badge, and trophy room slot. No gameplay advantage.",
		GamepassId = 0, -- Set in Studio
		Benefits = { "ExtraEmoteSlot", "LobbyBadge", "TrophyRoomSlot" },
	},
	{
		Id = "cosmetic_bundle",
		Name = "Starter Cosmetic Bundle",
		Description = "Unlock 3 starter cosmetics. Visual only.",
		GamepassId = 0,
		Benefits = { "StarterBundle" },
	},
}

--- Returns all cosmetic items.
--- @return table
function CosmeticConfig.getAll()
	return CosmeticConfig.Items
end

--- Returns items in a category.
--- @param category string
--- @return table
function CosmeticConfig.getByCategory(category: string)
	local result = {}
	for _, item in CosmeticConfig.Items do
		if item.Category == category then
			table.insert(result, item)
		end
	end
	return result
end

--- Returns a cosmetic item by id.
--- @param id string
--- @return table?
function CosmeticConfig.getById(id: string)
	for _, item in CosmeticConfig.Items do
		if item.Id == id then
			return item
		end
	end
	return nil
end

return CosmeticConfig
