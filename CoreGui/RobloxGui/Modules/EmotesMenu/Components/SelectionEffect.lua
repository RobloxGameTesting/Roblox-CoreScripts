local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)

local SelectionEffect = Roact.PureComponent:extend("SelectionEffect")

function SelectionEffect:render()
	local layout = Constants.Layouts[self.props.layout]
	local focusedSegmentIndex = self.props.emotesWheel.focusedSegmentIndex

	local rotation = 360 / Constants.EmotesPerPage * (focusedSegmentIndex - 1) + Constants.SegmentsStartRotation
	local halfInnerCircleSizeRatio = Constants.InnerCircleSizeRatio / 2

	local v = 360 / Constants.EmotesPerPage
	local yScale = Constants.InnerCircleSizeRatio * math.sin(math.rad(v / 2))

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Rotation = rotation,
		Visible = focusedSegmentIndex ~= 0,
	}, {
		SelectedLine = Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(0.5 + halfInnerCircleSizeRatio, -layout.SelectedLinePadding, 0.5, 0),
			Size = UDim2.new(1, 0, yScale, -layout.SelectedLinePadding),
			BackgroundTransparency = 1,
			Image = layout.SelectedLine,
			ZIndex = 4,
		}, {
			AsspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
				AspectRatio = layout.SelectedLineImageSize.X / layout.SelectedLineImageSize.Y,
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

return RoactRodux.connect(mapStateToProps, nil)(SelectionEffect)