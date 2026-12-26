local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardThumbnail = AvatarExperienceUIKit.ItemCardComponents.ItemCardThumbnail

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons

local function SlotItemCardThumbnail(props)
	local tokens = useTokens()

	local name
	if props.icon then
		name = if FFlagAXMigrateBuilderIcons then props.icon.name else props.icon
	else
		name = Foundation.Enums.IconName.PlusLarge
	end

	local variant
	if FFlagAXMigrateBuilderIcons then
		variant = if props.icon then props.icon.variant else Foundation.Enums.IconVariant.Regular
	end

	if props.url then
		return React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			Thumbnail = React.createElement(ItemCardThumbnail, { url = props.url }),
			Overlay = props.enableThumbnailOverlay and React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
				BackgroundTransparency = tokens.Color.Common.Shadow.Transparency,
				ZIndex = 2,
			}, {
				UICorner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, tokens.Radius.Medium),
				}),
			}),
		})
	end
	return React.createElement(React.Fragment, nil, {
		AddIconFrame = if props.icon and not props.ignoredUrl
			then React.createElement("Frame", {
				Size = props.iconFrameStyles and props.iconFrameStyles.Size or UDim2.fromOffset(30, 30),
				Position = if FFlagAXMigrateBuilderIcons then UDim2.new(0.5, 4, 0.5, 4) else UDim2.new(0.5, 3, 0.5, 3),
				BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
				BackgroundTransparency = tokens.Color.Surface.Surface_200.Transparency,
				ZIndex = 2,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				AddIcon = React.createElement(Icon, {
					name = if FFlagAXMigrateBuilderIcons
						then Foundation.Enums.IconName.PlusLarge
						else "icons/common/plus_heavy_small",

					size = props.iconFrameStyles and props.iconFrameStyles.iconSize or IconSize.Small,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				}),
			})
			else nil,

		SlotIcon = React.createElement(Icon, {
			name = name,
			variant = variant,
			size = if FFlagAXMigrateBuilderIcons then tokens.Size.Size_800 else IconSize.Large,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			style = tokens.Color.Shift.Shift_400,
		}),
	})
end

return SlotItemCardThumbnail