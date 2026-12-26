local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local RobloxTranslator = require(parent2.RobloxTranslator)
local text = RobloxTranslator:FormatByKey("Feature.NativeAds.Label.Ad")

local UIBlox = require(parent2.UIBlox)
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton

local Images = UIBlox.App.ImageSet.Images
local iconsmenumore_on = Images["icons/menu/more_on"]
local iconsmenumore_off = Images["icons/menu/more_off"]

local AdLabel = Roact.Component:extend("AdLabel")

function AdLabel:render()
	return Roact.createElement("Frame", {
		Position = UDim2.fromScale(0.995, 0.995),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromScale(0.11447368421, 0.10108771929),
		Visible = self.props.Visible,
	}, {
		Label = Roact.createElement("TextLabel", {
			LayoutOrder = 1,
			Text = text,
			TextColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			TextSize = 100,
			TextScaled = true,
			TextWrapped = false,
			Position = UDim2.fromScale(0.134084726, 0.5),
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromScale(0.40808394869, 0.77610536218),
		}),
		MenuButton = Roact.createElement(ImageSetButton, {
			LayoutOrder = 2,
			Image = self.props.isMenuOpen and iconsmenumore_on or iconsmenumore_off,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.4, 0),
			Position = UDim2.fromScale(0.76, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[Roact.Event.Activated] = self.props.onActivated,
		}, {
			UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
				AspectRatio = 1,
				AspectType = Enum.AspectType.ScaleWithParentSize,
			}),
		}),
	})
end

return AdLabel