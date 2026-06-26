--[[
	CosmeticShopController — full cosmetic shop UI with categories and purchase/equip.
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CosmeticConfig = require(ReplicatedStorage.Shared.Config.CosmeticConfig)
local Theme = require(ReplicatedStorage.Shared.UI.Theme)
local UIKit = require(ReplicatedStorage.Shared.UI.UIKit)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local CosmeticShopController = {
	_open = false,
	_profile = nil,
	_selectedCategory = "Hat",
}

--- Toggles the shop visibility.
function CosmeticShopController:Toggle()
	self._open = not self._open
	local gui = self:_getShopGui()
	if gui then
		gui.Visible = self._open
	end
end

function CosmeticShopController:_getShopGui(): Frame?
	local player = game.Players.LocalPlayer
	local hud = player.PlayerGui:FindFirstChild("SuspiciousHUD")
	return hud and hud:FindFirstChild("CosmeticShop") :: Frame?
end

--- Builds the cosmetic shop panel.
function CosmeticShopController:BuildShop()
	local player = game.Players.LocalPlayer
	local hud = player.PlayerGui:WaitForChild("SuspiciousHUD", 10)
	if not hud or hud:FindFirstChild("CosmeticShop") then
		return
	end

	local shop = UIKit.createPanel({
		Name = "CosmeticShop",
		Size = UDim2.new(0, 520, 0, 420),
		Position = UDim2.new(0.5, -260, 0.5, -210),
		Parent = hud,
	})
	shop.Visible = false
	shop.ZIndex = 10

	UIKit.createLabel({
		Text = "✨ COSMETIC SHOP",
		Size = UDim2.new(1, -80, 0, 36),
		Position = UDim2.new(0, 16, 0, 8),
		Parent = shop,
		Font = Theme.Fonts.Title,
		TextSize = 20,
		Color = Theme.Colors.Primary,
	})

	UIKit.createButton({
		Name = "CloseButton",
		Text = "✕",
		Size = UDim2.new(0, 32, 0, 32),
		Position = UDim2.new(1, -44, 0, 8),
		Parent = shop,
		Color = Theme.Colors.Danger,
		OnClick = function()
			self:Toggle()
		end,
	})

	-- Category tabs
	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, -24, 0, 32)
	tabBar.Position = UDim2.new(0, 12, 0, 48)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = shop

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.Parent = tabBar

	local categories = { "Hat", "Jacket", "Backpack", "Emote", "Trail", "VictoryPose", "SpawnEffect", "ProfileBanner" }
	for _, cat in categories do
		UIKit.createButton({
			Name = cat .. "Tab",
			Text = cat,
			Size = UDim2.new(0, 70, 0, 28),
			Parent = tabBar,
			Color = Theme.Colors.BackgroundLight,
			OnClick = function()
				self._selectedCategory = cat
				self:RefreshItems()
			end,
		})
	end

	-- Item grid
	local itemGrid = Instance.new("ScrollingFrame")
	itemGrid.Name = "ItemGrid"
	itemGrid.Size = UDim2.new(1, -24, 1, -100)
	itemGrid.Position = UDim2.new(0, 12, 0, 88)
	itemGrid.BackgroundTransparency = 1
	itemGrid.ScrollBarThickness = 4
	itemGrid.CanvasSize = UDim2.new(0, 0, 0, 0)
	itemGrid.Parent = shop

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.new(0, 150, 0, 100)
	gridLayout.CellPadding = UDim2.new(0, 8, 0, 8)
	gridLayout.Parent = itemGrid

	self:RefreshItems()
end

--- Refreshes item grid for selected category.
function CosmeticShopController:RefreshItems()
	local shop = self:_getShopGui()
	if not shop then return end

	local grid = shop:FindFirstChild("ItemGrid") :: ScrollingFrame
	if not grid then return end

	for _, child in grid:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local items = CosmeticConfig.getByCategory(self._selectedCategory)
	for _, item in items do
		local card = UIKit.createPanel({
			Name = item.Id,
			Size = UDim2.new(0, 150, 0, 100),
			Parent = grid,
		})

		local rarityColor = Theme.RarityColors[item.Rarity] or Theme.Colors.TextMuted
		card:FindFirstChildOfClass("UIStroke").Color = rarityColor

		UIKit.createLabel({
			Text = item.Name,
			Size = UDim2.new(1, -8, 0, 36),
			Position = UDim2.new(0, 4, 0, 4),
			Parent = card,
			Font = Theme.Fonts.Heading,
			TextSize = 12,
			Color = Theme.Colors.Text,
		})

		UIKit.createLabel({
			Text = item.Rarity,
			Size = UDim2.new(1, -8, 0, 16),
			Position = UDim2.new(0, 4, 0, 36),
			Parent = card,
			TextSize = 10,
			Color = rarityColor,
		})

		local owned = self._profile and table.find(self._profile.OwnedCosmetics or {}, item.Id)

		if owned then
			UIKit.createButton({
				Text = "Equip",
				Size = UDim2.new(0, 60, 0, 24),
				Position = UDim2.new(0, 4, 1, -28),
				Parent = card,
				Color = Theme.Colors.Accent,
				OnClick = function()
					RemoteRegistry.get("RequestEquipCosmetic"):FireServer(item.Id)
				end,
			})
		elseif item.Price then
			UIKit.createButton({
				Text = "🪙 " .. item.Price,
				Size = UDim2.new(0, 70, 0, 24),
				Position = UDim2.new(0, 4, 1, -28),
				Parent = card,
				Color = Theme.Colors.Primary,
				OnClick = function()
					RemoteRegistry.get("RequestPurchase"):FireServer(item.Id)
				end,
			})
		elseif item.BattlePassTier then
			UIKit.createLabel({
				Text = "BP Tier " .. item.BattlePassTier,
				Size = UDim2.new(1, -8, 0, 20),
				Position = UDim2.new(0, 4, 1, -24),
				Parent = card,
				TextSize = 10,
				Color = Theme.Colors.Warning,
			})
		end
	end

	local layout = grid:FindFirstChildOfClass("UIGridLayout")
	if layout then
		grid.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
	end
end

function CosmeticShopController:Init() end

function CosmeticShopController:Start()
	task.defer(function()
		task.wait(0.5)
		self:BuildShop()
	end)

	RemoteRegistry.get("ProfileUpdated").OnClientEvent:Connect(function(profile)
		self._profile = profile
		if self._open then
			self:RefreshItems()
		end
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.C then
			self:Toggle()
		end
	end)
end

return CosmeticShopController
