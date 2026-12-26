local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)

local SlotNumbers = Roact.PureComponent:extend("SlotNumbers")

function SlotNumbers:render()
	local layout = Constants.Layouts[self.props.layout]

	local children = {}

	for i = 1, Constants.EmotesPerPage do
		local degrees = 360 / Constants.EmotesPerPage * (i - 1) + Constants.SegmentsStartRotation
		local halfInnerCircleSizeRatio = Constants.InnerCircleSizeRatio / 2

		local slotNumberSize = Constants.SlotNumberSize
		local halfSlotNumberSize = slotNumberSize / 2

		local cos = math.cos(math.rad(degrees))
		local product = halfInnerCircleSizeRatio * cos

		local product2 = halfSlotNumberSize * cos
		local xScale = 0.5 + product + product2

		local sin = math.sin(math.rad(degrees))
		local product3 = halfInnerCircleSizeRatio * sin

		local product4 = halfSlotNumberSize * sin
		local yScale = 0.5 + product3 + product4

		children[i] = Roact.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(xScale, 0, yScale, 0),
			Size = UDim2.new(slotNumberSize, 0, slotNumberSize, 0),
			BackgroundTransparency = 1,
			TextScaled = true,
			TextSize = layout.SlotNumberTextSize,
			TextColor3 = Constants.Colors.White,
			Text = i,
			Font = layout.SlotNumberFont,
			ZIndex = 2,
		}, {
			TextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
				MaxTextSize = layout.SlotNumberTextSize,
			}),
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, children)
end

local function mapStateToProps(props)
	return { layout = props.layout }
end

return RoactRodux.connect(mapStateToProps, nil)(SlotNumbers)