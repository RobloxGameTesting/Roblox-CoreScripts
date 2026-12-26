local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function AssetSlot(props)
	local tokens = useTokens()

	if props.assetId then
		local rbxThumb = getRbxThumb(ThumbnailType.Asset, props.assetId, ThumbnailSize.Large)

		return React.createElement(Foundation.Image, {
			tag = "size-full-full radius-medium",
			Image = rbxThumb,
		})
	end
	return React.createElement(React.Fragment, nil, {
		PlaceholderIcon = React.createElement(Foundation.Icon, {
			name = props.placeholderIcon,
			size = IconSize.Large,
			variant = IconVariant.Filled,
			style = tokens.Color.Shift.Shift_400,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 1,
		}),

		PlusIconContainer = React.createElement(Foundation.View, {
			tag = "size-500-500 radius-circle bg-surface-300",
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 2,
		}, {
			PlusIcon = React.createElement(Foundation.Icon, {
				name = IconName.PlusSmall,
				size = IconSize.Small,
				variant = IconVariant.Filled,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
		}),
	})
end

return AssetSlot