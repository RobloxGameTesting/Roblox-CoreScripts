local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local Types = require(Graphing.Types)
local Positioner = require(Graphing.Components.Positioner)
local StyleUtil = require(Graphing.Util.StyleUtil)

function Point(props)
	local size = props.Size or StyleUtil.POINT_HANDLE_SIZE
	local outlineThickness = props.OutlineThickness or StyleUtil.POINT_HANDLE_OUTLINE_THICKNESS
	local color3 = props.Color3 or StyleUtil.POINT_HANDLE_COLOR3
	local outlineColor3 = props.OutlineColor3 or StyleUtil.POINT_HANDLE_OUTLINE_COLOR3

	return React.createElement(Positioner, {
		Position = props.Position,
		ZIndex = props.ZIndex,
		ref = props.positionerRef,
	}, {
		Outer = React.createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size + 2 * outlineThickness, size + 2 * outlineThickness),
			Image = props.Image or StyleUtil.POINT_HANDLE_IMAGE,
			ImageColor3 = if outlineThickness == 0 then color3 else outlineColor3,
			ImageTransparency = props.Transparency,
			BackgroundTransparency = 1,
			ZIndex = 1,
			[React.Tag] = props.Tag,
		}, props.children),
		Inner = outlineThickness > 0 and React.createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			Interactable = false,
			Selectable = false,
			Image = props.Image or StyleUtil.POINT_HANDLE_IMAGE,
			ImageColor3 = color3,
			ImageTransparency = props.Transparency,
			BackgroundTransparency = 1,
			ZIndex = 2,
			[React.Tag] = props.Tag,
		}),
	})
end

return Point