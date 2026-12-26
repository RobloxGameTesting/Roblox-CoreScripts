local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)

local Colors = UIBlox.App.Style.Colors
local withStyle = UIBlox.Style.withStyle

local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)
local SelectionGradient = require(parent.SelectionGradient)
local SelectionEffect = require(parent.SelectionEffect)
local WheelText = require(parent.WheelText)

local WheelBackground = Roact.PureComponent:extend("WheelBackground")

function WheelBackground:renderContent(alpha)
	local layout = Constants.Layouts[self.props.layout]

	return Roact.createElement("Folder", {}, {
		BackgroundCircleOverlay = if alpha
			then Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Colors.Flint:Lerp(Color3.new(0, 0, 0), alpha),
				BackgroundTransparency = Constants.WheelBackgroundTransparency * alpha,
			}, {
				Roact.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			})
			else Roact.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Image = layout.CircleBackground,
				ZIndex = 1,
			}),

		BackgroundGradient = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 2,
		}, {
			SelectionGradient = Roact.createElement(SelectionGradient),
		}),

		BackgroundImage = Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			Image = layout.SegmentedCircle,
			ZIndex = 3,
		}),

		Selection = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 4,
		}, {
			SelectionEffect = Roact.createElement(SelectionEffect),
		}),

		BackgroundText = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = 5,
		}, { MiddleText = Roact.createElement(WheelText) }),
	})
end

function WheelBackground:render()
	return withStyle(function(p)
		return self:renderContent(p.Settings.PreferredTransparency)
	end)
end

local function mapStateToProps(props)
	return { layout = props.layout }
end

return RoactRodux.connect(mapStateToProps, nil)(WheelBackground)