local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local Types = require(Graphing.Types)
local SidePositioner = require(Graphing.Components.SidePositioner)
local GridUtil = require(Graphing.Util.GridUtil)
local StyleUtil = require(Graphing.Util.StyleUtil)

local function isX(side): boolean -- 1 equivalent call inferred from this helper
	return side == Types.SIDE_TOP or side == Types.SIDE_BOTTOM
end

function ScaleTick(props)
	local length = props.Length
	local thickness = props.Thickness or StyleUtil.SCALE_TICK_THICKNESS
	local textPadding = props.TextPadding or StyleUtil.SCALE_TICK_LABEL_PADDING
	local v = props.HasLabel == nil or props.HasLabel

	local anchorPoint = GridUtil.getAnchorPointForSide(props.Side)
	local textAlignments, textYAlignment = GridUtil.getTextAlignmentsFromAnchorPoint(anchorPoint)
	local udim = if isX(props.Side) then UDim2.fromOffset(thickness, length) else UDim2.fromOffset(length, thickness) -- inferred equivalent call

	local sum = length + textPadding

	local udim_2 = UDim2.fromOffset(-2 * sum * anchorPoint.X + sum, -2 * sum * anchorPoint.Y + sum)

	return React.createElement(SidePositioner, {
		Side = props.Side,
		Position = props.Position,
		ZIndex = props.ZIndex,
	}, {
		Tick = React.createElement("Frame", {
			AnchorPoint = anchorPoint,
			Size = udim,
			BackgroundColor3 = props.Color3 or StyleUtil.SCALE_TICK_COLOR3,
			BorderSizePixel = 0,
		}, props.children),
		Label = v and React.createElement("TextLabel", {
			AnchorPoint = anchorPoint,
			Position = udim_2,
			Text = if props.Formatter then props.Formatter(props.Position) else tostring(props.Position),
			TextXAlignment = textAlignments,
			TextYAlignment = textYAlignment,
			BackgroundTransparency = 1,
			TextColor3 = props.Color3 or StyleUtil.SCALE_TICK_LABEL_COLOR3,
			TextSize = props.TextSize or StyleUtil.SCALE_TICK_LABEL_SIZE,
		}),
	})
end

return ScaleTick