local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local React = require(Packages.React)
local UIBlox = require(Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local udim = UDim2.fromOffset(4, 4)
local vector2 = Vector2.new(0.5, 0.5)
local udim_2 = UDim2.fromScale(0.8, 0.8)

local function CameraStatusDot(props)
	local style = useStyle()

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint or vector2,
		Size = if props.Size then props.Size else udim,
		BackgroundColor3 = style.Theme.OnlineStatus.Color,
		Position = props.Position or udim_2,
		ZIndex = props.ZIndex,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
end

return CameraStatusDot