local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useInspectAvatarTooltip = require(script.Parent.useInspectAvatarTooltip)

local FFlagProfileInspectAndBuyTooltipGamepadFocus = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyTooltipGamepadFocus)

local Popover = Foundation.Popover
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Radius = Foundation.Enums.Radius
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local ButtonVariant = Foundation.Enums.ButtonVariant

local forwardRef = React.forwardRef(function(p, p2)
	local tokens = useTokens()
	local inspectAvatarTooltip = useInspectAvatarTooltip()
	local localization = useLocalization({
		title = "Feature.Profile.Header.InspectAndBuy.Tooltip",
		body = "Feature.Profile.Description.InspectAndBuy",
	})

	React.useImperativeHandle(p2, function()
		return { onDismiss = inspectAvatarTooltip.onDismiss }
	end, { inspectAvatarTooltip.onDismiss })

	local appFocusRoot
	if FFlagProfileInspectAndBuyTooltipGamepadFocus then
		appFocusRoot = useAppFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
			isAutoFocusRoot = true,
			isFocusable = inspectAvatarTooltip.showTooltip,
		})
	end

	return React.createElement(Popover.Root, { isOpen = inspectAvatarTooltip.showTooltip }, {
		Anchor = React.createElement(Popover.Anchor, { anchorRef = p.anchorRef }),
		Content = React.createElement(Popover.Content, {
			side = PopoverSide.Right,
			align = PopoverAlign.Center,
			hasArrow = true,
			radius = Radius.Medium,
			backgroundStyle = tokens.Color.System.Contrast,
		}, {
			Layout = React.createElement(View, {
				tag = "col gap-xsmall auto-y padding-medium",
				Size = UDim2.fromOffset(160, 0),
				ref = if FFlagProfileInspectAndBuyTooltipGamepadFocus then appFocusRoot else nil,
			}, {
				Header = React.createElement(
					View,
					{ tag = "row flex-between align-y-center size-full-0 auto-y", LayoutOrder = 1 },
					{
						Title = React.createElement(Text, {
							Text = localization.title,
							tag = "auto-xy text-title-large content-inverse-emphasis",
						}),
						CloseButton = React.createElement(IconButton, {
							icon = IconName.X,
							size = IconSize.Small,
							onActivated = inspectAvatarTooltip.onDismiss,
							variant = ButtonVariant.OverMedia,
						}),
					}
				),
				Body = React.createElement(Text, {
					Text = localization.body,
					tag = "size-full-0 auto-y text-body-medium content-inverse-default",
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 2,
				}),
			}),
		}),
	})
end)

return forwardRef