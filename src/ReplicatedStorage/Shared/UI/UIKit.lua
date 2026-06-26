--[[
	UIKit — reusable UI component factory for consistent professional styling.
]]

local Theme = require(script.Parent.Theme)

local UIKit = {}

--- Applies rounded corners to a GuiObject.
--- @param instance GuiObject
--- @param radius number?
function UIKit.addCorner(instance: GuiObject, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = instance
end

--- Applies padding to a GuiObject.
--- @param instance GuiObject
--- @param padding number?
function UIKit.addPadding(instance: GuiObject, padding: number?)
	local pad = Instance.new("UIPadding")
	local p = padding or 12
	pad.PaddingTop = UDim.new(0, p)
	pad.PaddingBottom = UDim.new(0, p)
	pad.PaddingLeft = UDim.new(0, p)
	pad.PaddingRight = UDim.new(0, p)
	pad.Parent = instance
end

--- Creates a styled frame panel.
--- @param props table
--- @return Frame
function UIKit.createPanel(props: { Name: string?, Size: UDim2?, Position: UDim2?, Parent: Instance?, Transparency: number? }): Frame
	local frame = Instance.new("Frame")
	frame.Name = props.Name or "Panel"
	frame.Size = props.Size or UDim2.new(0, 300, 0, 200)
	frame.Position = props.Position or UDim2.new(0, 0, 0, 0)
	frame.BackgroundColor3 = Theme.Colors.Surface
	frame.BackgroundTransparency = props.Transparency or 0.05
	frame.BorderSizePixel = 0
	frame.Parent = props.Parent
	UIKit.addCorner(frame)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Colors.Border
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = frame

	return frame
end

--- Creates a styled text label.
--- @param props table
--- @return TextLabel
function UIKit.createLabel(props: { Name: string?, Text: string?, Size: UDim2?, Position: UDim2?, Parent: Instance?, Font: Enum.Font?, TextSize: number?, Color: Color3?, BackgroundTransparency: number? }): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = props.Name or "Label"
	label.Size = props.Size or UDim2.new(1, 0, 0, 24)
	label.Position = props.Position or UDim2.new(0, 0, 0, 0)
	label.BackgroundTransparency = props.BackgroundTransparency or 1
	label.Text = props.Text or ""
	label.TextColor3 = props.Color or Theme.Colors.Text
	label.Font = props.Font or Theme.Fonts.Body
	label.TextSize = props.TextSize or 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = props.Parent
	return label
end

--- Creates a styled button.
--- @param props table
--- @return TextButton
function UIKit.createButton(props: { Name: string?, Text: string?, Size: UDim2?, Position: UDim2?, Parent: Instance?, Color: Color3?, OnClick: (() -> ())? }): TextButton
	local button = Instance.new("TextButton")
	button.Name = props.Name or "Button"
	button.Size = props.Size or UDim2.new(0, 120, 0, 36)
	button.Position = props.Position or UDim2.new(0, 0, 0, 0)
	button.BackgroundColor3 = props.Color or Theme.Colors.Primary
	button.Text = props.Text or "Button"
	button.TextColor3 = Theme.Colors.TextDark
	button.Font = Theme.Fonts.Heading
	button.TextSize = 14
	button.AutoButtonColor = true
	button.BorderSizePixel = 0
	button.Parent = props.Parent
	UIKit.addCorner(button, 8)

	if props.OnClick then
		button.MouseButton1Click:Connect(props.OnClick)
	end

	return button
end

--- Creates a top bar HUD element.
--- @param parent Instance
--- @param name string
--- @param width number
--- @return Frame
function UIKit.createHUDChip(parent: Instance, name: string, width: number): Frame
	local chip = UIKit.createPanel({
		Name = name,
		Size = UDim2.new(0, width, 0, 36),
		Parent = parent,
		Transparency = 0.15,
	})
	chip.BackgroundColor3 = Theme.Colors.BackgroundLight
	return chip
end

return UIKit
