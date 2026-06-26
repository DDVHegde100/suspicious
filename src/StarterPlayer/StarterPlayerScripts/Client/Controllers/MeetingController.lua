--[[
	MeetingController — meeting overlay + vote panel during voting phase.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Shared.UI.Theme)
local UIKit = require(ReplicatedStorage.Shared.UI/UIKit)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local MeetingController = {
	_overlay = nil,
}

function MeetingController:Init() end

function MeetingController:Start()
	RemoteRegistry.get("MeetingCalled").OnClientEvent:Connect(function(data)
		self:_showMeetingUI(data)
	end)

	RemoteRegistry.get("RoundStateChanged").OnClientEvent:Connect(function(state)
		if state.Phase == "Voting" then
			self:_showVotePanel()
		end
	end)

	RemoteRegistry.get("MeetingResults").OnClientEvent:Connect(function(result)
		self:_hideOverlay()
		self:_showResults(result)
	end)

	RemoteRegistry.get("AccusationResult").OnClientEvent:Connect(function(result)
		self:_showAccusationResult(result)
	end)
end

function MeetingController:_hideOverlay()
	if self._overlay then
		self._overlay:Destroy()
		self._overlay = nil
	end
end

function MeetingController:_showMeetingUI(data: { any })
	local gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	self:_hideOverlay()
	local overlay = UIKit.createPanel({
		Name = "MeetingOverlay",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		Parent = gui,
		Transparency = 0.35,
	})
	overlay.BackgroundColor3 = Theme.Colors.Background
	overlay.ZIndex = 20
	self._overlay = overlay

	UIKit.createLabel({
		Text = "🚨 emergency meeting",
		Size = UDim2.new(0, 500, 0, 40),
		Position = UDim2.new(0.5, -250, 0.25, 0),
		Parent = overlay,
		Font = Theme.Fonts.Title,
		TextSize = 26,
		Color = Theme.Colors.Danger,
	}).TextXAlignment = Enum.TextXAlignment.Center

	UIKit.createLabel({
		Name = "MeetingSubtext",
		Text = "discuss who seems suspicious...",
		Size = UDim2.new(0, 500, 0, 30),
		Position = UDim2.new(0.5, -250, 0.32, 0),
		Parent = overlay,
		TextSize = 14,
		Color = Theme.Colors.TextMuted,
	}).TextXAlignment = Enum.TextXAlignment.Center

	task.delay(data.Duration or 60, function()
		local sub = overlay:FindFirstChild("MeetingSubtext")
		if sub and sub:IsA("TextLabel") then
			sub.Text = "voting started — pick someone to eject"
		end
	end)
end

function MeetingController:_showVotePanel()
	local overlay = self._overlay
	if not overlay then return end

	local existing = overlay:FindFirstChild("VoteList")
	if existing then existing:Destroy() end

	local list = Instance.new("ScrollingFrame")
	list.Name = "VoteList"
	list.Size = UDim2.new(0, 320, 0, 280)
	list.Position = UDim2.new(0.5, -160, 0.42, 0)
	list.BackgroundTransparency = 0.3
	list.BackgroundColor3 = Theme.Colors.Surface
	list.ScrollBarThickness = 4
	list.Parent = overlay
	UIKit.addCorner(list)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list

	local localPlayer = game.Players.LocalPlayer
	for _, other in game.Players:GetPlayers() do
		if other ~= localPlayer then
			UIKit.createButton({
				Text = "vote: " .. other.DisplayName,
				Size = UDim2.new(1, -12, 0, 36),
				Parent = list,
				Color = Theme.Colors.BackgroundLight,
				OnClick = function()
					RemoteRegistry.get("RequestVote"):FireServer(other.UserId)
					self:_hideOverlay()
				end,
			})
		end
	end

	UIKit.createButton({
		Text = "skip vote",
		Size = UDim2.new(1, -12, 0, 36),
		Parent = list,
		Color = Theme.Colors.SurfaceHover,
		OnClick = function()
			RemoteRegistry.get("RequestVote"):FireServer(localPlayer.UserId)
			self:_hideOverlay()
		end,
	})

	task.defer(function()
		list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
	end)
end

function MeetingController:_showResults(result: { any })
	local gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	local toast = UIKit.createPanel({
		Size = UDim2.new(0, 420, 0, 56),
		Position = UDim2.new(0.5, -210, 0.5, -28),
		Parent = gui,
	})
	toast.BackgroundColor3 = result.WasAgent and Color3.fromRGB(30, 70, 45) or Color3.fromRGB(70, 30, 35)
	toast.ZIndex = 30

	UIKit.createLabel({
		Text = if result.EjectedPlayerId
			then (result.WasAgent and "✓ agent ejected" or "✗ innocent ejected")
			else "no ejection (tie)",
		Parent = toast,
		Font = Theme.Fonts.Heading,
		TextSize = 18,
	}).TextXAlignment = Enum.TextXAlignment.Center

	task.delay(5, function()
		toast:Destroy()
	end)
end

function MeetingController:_showAccusationResult(result: { any })
	local gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	local toast = UIKit.createPanel({
		Size = UDim2.new(0, 360, 0, 44),
		Position = UDim2.new(0.5, -180, 0.4, 0),
		Parent = gui,
	})
	toast.BackgroundColor3 = result.Success and Color3.fromRGB(30, 70, 45) or Color3.fromRGB(70, 30, 35)
	toast.ZIndex = 25

	UIKit.createLabel({
		Text = result.Success and "correct accusation!" or "wrong accusation...",
		Parent = toast,
		Font = Theme.Fonts.Heading,
		TextSize = 16,
	}).TextXAlignment = Enum.TextXAlignment.Center

	task.delay(4, function()
		toast:Destroy()
	end)
end

return MeetingController
