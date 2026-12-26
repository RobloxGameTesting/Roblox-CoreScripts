local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent
local React = require(parent.React)

local Dash = require(parent.Dash)
local useDesignTokens = require(parent.Style).useDesignTokens

local function FlexLayout(props)
	local designTokens = useDesignTokens()

	local margin = if props.flexSlot and props.rigidSlot then props.margin or designTokens.Size.Size_400 else 0
	local flexDirection = props.flexDirection or Enum.FillDirection.Horizontal
	local reverse = props.reverse or false

	local state, setState = React.useBinding(Vector2.new(0, 0))
	local callback = React.useCallback(function(vector: Vector2): UDim2
		if flexDirection == Enum.FillDirection.Horizontal then
			return UDim2.new(1, -(vector.X + margin), 1, 0)
		end
		return UDim2.new(1, 0, 1, -(vector.Y + margin))
	end, { flexDirection, margin })

	local clone = table.clone(props)

	clone.flexDirection = nil
	clone.reverse = nil
	clone.rigidSlot = nil
	clone.flexSlot = nil
	clone.margin = nil
	clone.padding = nil

	return React.createElement(
		"Frame",
		Dash.join({
			Size =
				if flexDirection == Enum.FillDirection.Horizontal then UDim2.fromScale(1, 0) else UDim2.fromScale(0, 1),
			AutomaticSize =
				if flexDirection == Enum.FillDirection.Horizontal then Enum.AutomaticSize.Y else Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, clone),
		{
			UILayout = React.createElement("UIListLayout", {
				FillDirection = flexDirection,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, margin),
			}),
			Padding = if props.padding
				then React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, props.padding.top or 0),
					PaddingRight = UDim.new(0, props.padding.right or 0),
					PaddingBottom = UDim.new(0, props.padding.bottom or 0),
					PaddingLeft = UDim.new(0, props.padding.left or 0),
				})
				else nil,

			Flex = if props.flexSlot
				then React.createElement("Frame", {
					LayoutOrder = if reverse then 1 else 0,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = state:map(callback),
				}, props.flexSlot)
				else nil,

			Rigid = if props.rigidSlot
				then React.createElement("Frame", {
					LayoutOrder = if reverse then 0 else 1,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = if flexDirection == Enum.FillDirection.Horizontal
						then UDim2.new(0, 0, 1, 0)
						else UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					[React.Change.AbsoluteSize] = function(guiObject)
						setState(guiObject.AbsoluteSize)
					end,
				}, props.rigidSlot)
				else nil,
		}
	)
end

return FlexLayout