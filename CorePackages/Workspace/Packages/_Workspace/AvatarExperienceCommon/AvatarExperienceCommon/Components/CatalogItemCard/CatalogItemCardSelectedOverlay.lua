local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(parent.UIBlox)
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardComponents = AvatarExperienceUIKit.ItemCardComponents

local ItemCardIcon = ItemCardComponents.ItemCardIcon
local ItemCardBadge = ItemCardComponents.ItemCardBadge
local Responsive = require(parent.Responsive)
local useLastInput = Responsive.useLastInput
local useIsSpatial = Responsive.useIsSpatial
local useSelectedOverlayButton = require(script.Parent.useSelectedOverlayButton)

local FFlagAXInventoryDurablesSupport = AvatarExperienceFlags.FFlagAXInventoryDurablesSupport
local FFlagAXFixBadgeStatusConfigOptions = AvatarExperienceFlags.FFlagAXFixBadgeStatusConfigOptions
local FFlagAXShowFaeUpsell = AvatarExperienceFlags.FFlagAXShowFaeUpsell
local FFlagAXMarketplaceItemCardIndicatorStack = AvatarExperienceFlags.FFlagAXMarketplaceItemCardIndicatorStack

local function fn(badge)
	local list = {
		{ type = "icon", icon = badge.icon },
	}

	if badge.text then
		table.insert(list, { type = "text", text = badge.text })
	end

	return list
end

local function CatalogItemCardSelectedOverlay(props)
	local tokens = useTokens()
	local v, v2, yOffset

	if FFlagAXMarketplaceItemCardIndicatorStack then
		local selectedOverlayButton = useSelectedOverlayButton(props.buttonText ~= nil)
		v = selectedOverlayButton.isVisible
		v2 = selectedOverlayButton.bottomOffset
		yOffset = selectedOverlayButton.height
	else
		local lastInput = useLastInput()
		local isSpatial = useIsSpatial()
		v = not (lastInput == Responsive.Input.Directional and not isSpatial)
		v2 = tokens.Gap.XXSmall
		yOffset = tokens.Size.Size_700
	end

	return React.createElement(
		"Frame",
		{ BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 },
		{
			CatalogItemCardSelectedOverlayCornerRadius = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			}),
			CatalogItemCardSelectedOverlayStroke = if not props.suppressBorder
				then React.createElement("UIStroke", {
					Color = tokens.Color.Content.Emphasis.Color3,
					Transparency = tokens.Color.Content.Emphasis.Transparency,
					Thickness = tokens.Stroke.Standard,
					LineJoinMode = Enum.LineJoinMode.Round,
					[React.Tag] = "data-testid=selection-stroke",
				})
				else nil,

			CatalogItemCardSelectedOverlayBadge = if props.badge
				then React.createElement(View, {
					tag = "padding-top-small padding-left-small",
					Size = UDim2.fromScale(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
				}, {
					Badge = React.createElement(ItemCardBadge, {
						content = if FFlagAXFixBadgeStatusConfigOptions or FFlagAXShowFaeUpsell
							then fn(props.badge)
							else {
								{ type = "icon", icon = props.badge.icon },
								{ type = "text", text = props.badge.text },
							},
						displayBorder = true,
					}),
				})
				else nil,

			CatalogItemCardSelectedOverlayItemStatusIcon = if FFlagAXInventoryDurablesSupport and props.itemStatusIcon and not props.badge
				then React.createElement(View, {
					tag = "padding-top-small padding-left-small",
					Size = UDim2.fromScale(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
				}, {
					Icon = React.createElement(ItemCardIcon, { icon = props.itemStatusIcon }),
				})
				else nil,

			CatalogItemCardSelectedOverlayButton = if v and props.buttonText
				then React.createElement(Button, {
					text = props.buttonText,
					buttonType = ButtonType.PrimarySystem,
					onActivated = props.onActivated,
					isDisabled = false,
					anchorPoint = Vector2.new(0.5, 1),
					position = UDim2.new(0.5, 0, 1, -v2),
					size = UDim2.new(1, -(tokens.Gap.XXSmall * 2), 0, yOffset),
					fontStyle = "CaptionHeader",
				})
				else nil,
		}
	)
end

return CatalogItemCardSelectedOverlay