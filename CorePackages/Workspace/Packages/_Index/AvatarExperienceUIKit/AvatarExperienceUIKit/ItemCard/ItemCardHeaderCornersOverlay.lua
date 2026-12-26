local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXItemCardComponentsMemo = AvatarExperienceFlags.FFlagAXItemCardComponentsMemo
local FFlagAXMarketplaceItemCardIndicatorStack = AvatarExperienceFlags.FFlagAXMarketplaceItemCardIndicatorStack
local FFlagAXMarketplaceLicensingItemCards = AvatarExperienceFlags.FFlagAXMarketplaceLicensingItemCards

local function CornerSlot(props)
	local constrainedWidth = if FFlagAXMarketplaceLicensingItemCards then props.constrainedWidth else nil
	return React.createElement("Frame", {
		AutomaticSize = if constrainedWidth then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = if constrainedWidth then UDim2.new(constrainedWidth.Scale, constrainedWidth.Offset, 0, 0) else nil,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ClipsDescendants = constrainedWidth ~= nil,
		ZIndex = props.ZIndex,
	}, props.children)
end

local function ItemCardHeaderCornersOverlay(props)
	local tokens = useTokens()
	local small = tokens.Gap.Small

	local v = if FFlagAXMarketplaceItemCardIndicatorStack then small + (props.bottomInset or 0) else small

	return React.createElement(React.Fragment, nil, {
		ItemCardHeaderTopLeftSlot = if props.topLeftSlot
			then React.createElement(CornerSlot, {
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromOffset(small, small),
				constrainedWidth = if props.constrainTopLeftSlot then UDim.new(1, -2 * small) else nil,
				ZIndex = props.ZIndex or 2,
			}, props.topLeftSlot)
			else nil,

		ItemCardHeaderTopRightSlot = if props.topRightSlot
			then React.createElement(CornerSlot, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -small, 0, small),
				ZIndex = props.ZIndex or 2,
			}, props.topRightSlot)
			else nil,

		ItemCardHeaderBottomLeftSlot = if props.bottomLeftSlot
			then React.createElement(CornerSlot, {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, small, 1, -v),
				ZIndex = props.ZIndex or 2,
			}, props.bottomLeftSlot)
			else nil,

		ItemCardHeaderBottomRightSlot = if props.bottomRightSlot
			then React.createElement(CornerSlot, {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -small, 1, -v),
				ZIndex = props.ZIndex or 2,
			}, props.bottomRightSlot)
			else nil,
	})
end

return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardHeaderCornersOverlay) else ItemCardHeaderCornersOverlay