local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useStyle = UIBlox.Core.Style.useStyle

local Button = Foundation.Button
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local TextKeys = require(ProfileQRCode.Common.TextKeys)
local useLocalization = Localization.Hooks.useLocalization
local useLocalUserInfo = require(ProfileQRCode.Utils.useLocalUserInfo)
local useCombinedUserName = require(ProfileQRCode.Utils.useCombinedUserName)
local useAnalytics = require(ProfileQRCode.Analytics.useAnalytics)
local EventNames = require(ProfileQRCode.Analytics.EventNames)
local useTokens = Foundation.Hooks.useTokens

local function QRCodeFriendRequestNotificationV2(props)
	local tokens = useTokens()
	local localization = useLocalization({
		notificationRequest = TextKeys.NotificationRequestText,
		accept = "CommonUI.Controls.Action.Accept",
		dismiss = "CommonUI.Messages.Action.Dismiss",
	})
	local style = useStyle()
	local localUserInfo = useLocalUserInfo(props.userId)
	local combinedUserName = useCombinedUserName(props.userId)
	local text
	if combinedUserName ~= "" then
		text = combinedUserName .. " @" .. (localUserInfo.username or "")
	else
		text = localUserInfo and (localUserInfo.displayName or localUserInfo.username) or ""
	end

	local analytics = useAnalytics()

	local isDisabled, setIsDisabled = React.useState(false)

	React.useEffect(function()
		setIsDisabled(false)
	end, { props.userId })

	React.useEffect(function()
		analytics.fireEvent(EventNames.QRPageFriendRequestBannerShown, {
			qrCodeBannerQueueSize = props.notificationQueueSize,
		})
	end, { props.userId, analytics.fireEvent, props.notificationQueueSize })

	return React.createElement(View, {
		ZIndex = 2,
		tag = "col gap-medium size-full-0 auto-y padding-medium stroke-standard stroke-default radius-medium bg-surface-0",
		sizeConstraint = {
			MaxSize = Vector2.new(640, math.huge),
			MinSize = Vector2.new(0, 0),
		},
	}, {
		HeaderRow = React.createElement(
			View,
			{ tag = "row align-y-top gap-medium size-full-0 auto-y", LayoutOrder = 1 },
			{
				AvatarSlot = React.createElement(
					View,
					{ tag = "no-flex auto-xy", LayoutOrder = 1 },
					{
						UserTile = React.createElement(UserTile, {
							userId = props.userId,
							layoutMode = LayoutMode.compact,
							userPresenceType = Foundation.Enums.UserPresence.None,
							avatarSize = UDim2.new(0, tokens.Size.Size_1000, 0, tokens.Size.Size_1000),
						}),
					}
				),
				ContentColumn = React.createElement(
					View,
					{ tag = "col fill gap-xsmall auto-y", LayoutOrder = 2 },
					{
						Username = React.createElement(StyledTextLabel, {
							layoutOrder = 1,
							text = text,
							fontStyle = style.Font.Header2,
							colorStyle = style.Theme.TextDefault,
							size = UDim2.new(1, 0, 0, tokens.Size.Size_500),
							automaticSize = Enum.AutomaticSize.Y,
							textXAlignment = Enum.TextXAlignment.Left,
							textYAlignment = Enum.TextYAlignment.Center,
							textWrapped = true,
						}),
						Description = React.createElement(StyledTextLabel, {
							layoutOrder = 2,
							text = localization.notificationRequest,
							fontStyle = style.Font.Body,
							colorStyle = style.Theme.TextDefault,
							size = UDim2.new(1, 0, 0, tokens.Size.Size_700),
							automaticSize = Enum.AutomaticSize.Y,
							textXAlignment = Enum.TextXAlignment.Left,
							textYAlignment = Enum.TextYAlignment.Center,
							textWrapped = true,
							lineHeight = 1,
						}),
						ButtonRow = React.createElement(
							View,
							{ tag = "row gap-small size-full-0 auto-y padding-top-large", LayoutOrder = 3 },
							{
								AcceptSlot = React.createElement(
									View,
									{ tag = "fill auto-xy", LayoutOrder = 1 },
									{
										AcceptButton = React.createElement(Button, {
											text = localization.accept,
											variant = ButtonVariant.Emphasis,
											size = InputSize.Small,
											fillBehavior = FillBehavior.Fill,
											isDisabled = isDisabled,
											onActivated = function()
												setIsDisabled(true)
												props.onAccept(props.userId)
											end,
										}),
									}
								),
								DismissSlot = React.createElement(
									View,
									{ tag = "fill auto-xy", LayoutOrder = 2 },
									{
										DismissButton = React.createElement(Button, {
											text = localization.dismiss,
											variant = ButtonVariant.Standard,
											size = InputSize.Small,
											fillBehavior = FillBehavior.Fill,
											onActivated = props.onClose,
										}),
									}
								),
							}
						),
					}
				),
			}
		),
	})
end

return QRCodeFriendRequestNotificationV2