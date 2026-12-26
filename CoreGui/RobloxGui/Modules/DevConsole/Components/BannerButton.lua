local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Immutable = require(script.Parent.Parent.Immutable)
local Constants = require(script.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor
local ArrowWidth = Constants.GeneralFormatting.ArrowWidth
local RightArrow = Constants.Image.RightArrow
local DownArrow = Constants.Image.DownArrow

local BannerButton = Roact.Component:extend("BannerButton")

function BannerButton:render()
	local v = self.props[Roact.Children] or {}

	local size = self.props.size
	local pos = self.props.pos
	local isExpandable = self.props.isExpandable
	local isExpanded = self.props.isExpanded
	local layoutOrder = self.props.layoutOrder
	local inset = self.props.inset or 0
	local hideLines = self.props.hideLines

	local onButtonPress = self.props.onButtonPress
	local onMouseEnter = self.props.onMouseEnter
	local onMouseLeave = self.props.onMouseLeave
	local onMouseMove = self.props.onMouseMove
	local onMouse2Click = self.props.onMouse2Click

	local v2 = {
		BannerButtonArrow = onButtonPress and Roact.createElement("ImageLabel", {
			Visible = isExpandable,
			Image = isExpanded and DownArrow or RightArrow,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, ArrowWidth, 0, ArrowWidth),
			Position = UDim2.new(0, inset, 0.5, -ArrowWidth / 2),
		}),
	}

	if not hideLines then
		v2.HorizontalLineTop = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, LineWidth),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})

		v2.HorizontalLineBottom = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, LineWidth),
			Position = UDim2.new(0, 0, 1, -LineWidth),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	return Roact.createElement("ImageButton", {
		Size = size,
		Position = pos,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		[Roact.Event.Activated] = onButtonPress,
		[Roact.Event.MouseEnter] = onMouseEnter,
		[Roact.Event.MouseLeave] = onMouseLeave,
		[Roact.Event.MouseMoved] = onMouseMove,
		[Roact.Event.MouseButton2Click] = onMouse2Click,
	}, Immutable.JoinDictionaries(v2, v))
end

return BannerButton