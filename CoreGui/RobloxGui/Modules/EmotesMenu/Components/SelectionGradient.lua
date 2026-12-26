local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)

local SelectionGradient = Roact.PureComponent:extend("SelectionGradient")

function SelectionGradient:render()
	local layout = Constants.Layouts[self.props.layout]

	local focusedSegmentIndex = self.props.emotesWheel.focusedSegmentIndex
	local rotation = 360 / Constants.EmotesPerPage * (focusedSegmentIndex - 1) + Constants.SegmentsStartRotation

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Rotation = rotation,
		Visible = focusedSegmentIndex ~= 0,
	}, {
		SelectedGradient = Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0.5, 0, 1, 0),
			BackgroundTransparency = 1,
			ImageTransparency = Constants.GradientTransparency,
			Image = layout.SelectedGradient,
			ZIndex = 2,
		}, {
			AsspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
				AspectRatio = layout.SelectedGradientImageSize.X / layout.SelectedGradientImageSize.Y,
			}),

			SizeConstraint = Roact.createElement("UISizeConstraint", {
				MaxSize = layout.SelectedGradientImageSize,
			}),
		}),
	})
end

local function mapStateToProps(props)
	return {
		emotesWheel = props.emotesWheel,
		layout = props.layout,
	}
end

return RoactRodux.connect(mapStateToProps, nil)(SelectionGradient)