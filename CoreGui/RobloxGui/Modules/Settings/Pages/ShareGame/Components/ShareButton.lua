local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Theme = require(RobloxGui.Modules.Settings.Theme)

local font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold")
local textSize = Theme.textSize(19)
local color = Color3.fromRGB(222, 225, 227)
local white = Color3.fromRGB(255, 255, 255)

local ShareButton = Roact.PureComponent:extend("ShareButton")

function ShareButton:init()
	self.state = { isHovering = false }
end

function ShareButton:render()
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder
	local onShare = self.props.onShare
	local isEnabled = self.props.isEnabled
	local text = self.props.text

	local children = ({})
	children.Border = Roact.createElement("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = if self.state.isHovering and isEnabled then color else white,
		Thickness = Theme.DefaultStokeThickness,
		Transparency = if isEnabled then 0 else 0.5,
	})
	children.UICorner = Roact.createElement("UICorner", { CornerRadius = Theme.DefaultCornerRadius })

	return Roact.createElement("TextButton", {
		LayoutOrder = layoutOrder,
		Size = size,
		Text = text,
		TextSize = textSize,
		Font = font,
		AutoButtonColor = false,
		BackgroundColor3 = if self.state.isHovering and isEnabled then color else white,
		Transparency = if isEnabled then 0 else 0.5,

		[Roact.Event.Activated] = function()
			if isEnabled then
				onShare()
			end
		end,
		[Roact.Event.InputBegan] = function()
			self:setState({ isHovering = true })
		end,
		[Roact.Event.InputEnded] = function()
			self:setState({ isHovering = false })
		end,
	}, children)
end

return ShareButton