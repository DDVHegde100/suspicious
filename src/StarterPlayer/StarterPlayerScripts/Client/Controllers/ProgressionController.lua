--[[
	ProgressionController — client-side profile, achievements, and challenge display.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local ProgressionController = {
	_profile = nil,
}

--- Gets the cached player profile.
--- @return table?
function ProgressionController:GetProfile()
	return self._profile
end

function ProgressionController:Init() end

function ProgressionController:Start()
	RemoteRegistry.get("ProfileUpdated").OnClientEvent:Connect(function(profile)
		self._profile = profile
	end)

	RemoteRegistry.get("AchievementUnlocked").OnClientEvent:Connect(function(achievement)
		self:_showAchievementToast(achievement)
	end)
end

--- Shows a brief achievement unlock notification.
--- @param achievement table
function ProgressionController:_showAchievementToast(achievement: { any })
	local player = game.Players.LocalPlayer
	local gui = player.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.new(0, 350, 0, 50)
	toast.Position = UDim2.new(0.5, -175, 0.8, 0)
	toast.BackgroundTransparency = 0.2
	toast.BackgroundColor3 = Color3.fromRGB(60, 40, 100)
	toast.TextColor3 = Color3.fromRGB(255, 220, 100)
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 16
	toast.Text = "🏆 Achievement: " .. achievement.Name
	toast.Parent = gui

	task.delay(4, function()
		toast:Destroy()
	end)
end

return ProgressionController
