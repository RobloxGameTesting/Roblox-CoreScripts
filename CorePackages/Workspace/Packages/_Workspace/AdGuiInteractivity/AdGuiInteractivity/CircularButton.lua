local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local UIBlox = require(parent2.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local CircularButton = Roact.Component:extend("CircularButton")

function CircularButton:render()
	local visible = if typeof(self.props.Transparency) == "table"
		then self.props.Transparency:map(function(value)
			return value < 1 and self.props.Visible
		end)
		else self.props.Visible and self.props.Transparency < 1

	return Roact.createElement("TextButton", {
		Size = UDim2.fromScale(self.props.HorizontalScale, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = self.props.Position,
		AnchorPoint = self.props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(17, 18, 19),
		Transparency = self.props.Transparency,
		Text = "",
		Visible = visible,
		AutoButtonColor = self.props.AutoButtonColor,
		[Roact.Event.Activated] = self.props.onActivated,
	}, {
		UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.ScaleWithParentSize,
		}),

		UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		ImageLabel = Roact.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			Size = self.props.ImageSize,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Image = self.props.Image,
			ImageTransparency = self.props.Transparency,
		}),
	})
end

return CircularButton