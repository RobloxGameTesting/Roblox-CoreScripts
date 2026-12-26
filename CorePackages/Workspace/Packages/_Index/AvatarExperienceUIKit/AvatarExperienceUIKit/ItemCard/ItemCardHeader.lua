local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXItemCardComponentsMemo = AvatarExperienceFlags.FFlagAXItemCardComponentsMemo

local function ItemCardHeader(props)
	local designTokens = useDesignTokens()
	local udim = UDim.new(0, designTokens.Radius.Medium)

	local shimmer = designTokens.Color.Common.Shimmer

	return React.createElement("Frame", {
		Size = if props.Size then props.Size else UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = shimmer.Color3,
		BackgroundTransparency = props.BackgroundTransparency or shimmer.Transparency,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
	}, {
		CornerRadius = React.createElement("UICorner", { CornerRadius = udim }),
		AspectRatio = if not props.Size
			then React.createElement("UIAspectRatioConstraint", {
				AspectRatio = props.aspectRatio or 1,
				AspectType = Enum.AspectType.FitWithinMaxSize,
				DominantAxis = Enum.DominantAxis.Width,
			})
			else nil,

		ItemCardHeaderChildren = React.createElement(React.Fragment, nil, props.children),
		ItemCardHeaderOverlaySlot = props.overlaySlot,
	})
end

return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardHeader) else ItemCardHeader