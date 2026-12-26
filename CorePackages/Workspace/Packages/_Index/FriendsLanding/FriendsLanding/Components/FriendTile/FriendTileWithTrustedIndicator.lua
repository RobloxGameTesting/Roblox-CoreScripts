local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)

local React = dependencies.React
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local llama = LuaSocialLibrariesDeps.llama
local VerifiedBadges = require(parent.VerifiedBadges)

local UIBlox = dependencies.UIBlox
local useStyle = UIBlox.Core.Style.useStyle
local PlayerTile = UIBlox.App.Tile.PlayerTile
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport
local PlayerContext = UIBlox.App.Indicator.PlayerContext

local RoduxPresence = dependencies.RoduxPresence
local PresenceType = RoduxPresence.Enums.PresenceType

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local Text = Foundation.Text
local Skeleton = Foundation.Skeleton
local Enums = Foundation.Enums
local StateLayerAffordance = Enums.StateLayerAffordance

local GetFFlagLuaAppEnableOpenTypeSupport = require(parent.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck

local v = {
	userPresence = nil,
	index = 1,
	openPlayerProfile = nil,
	buttons = nil,
	trustedConnection = false,
	isVerified = false,
}

local function FriendTileWithTrustedIndicator(props)
	props = llama.Dictionary.join(v, props or {})
	local style = useStyle()
	local tokens = useTokens()
	local localization = useLocalization({ trustedText = "Feature.Friends.TrustedConnection.Label.Trusted" })

	local icon, iconColor, iconTransparency
	local textDefault = style.Theme.TextDefault

	if props.relevancyInfo then
		iconColor = props.relevancyInfo.iconColor
		icon = props.relevancyInfo.icon
		iconTransparency = props.relevancyInfo.iconTransparency
	end

	return React.createElement(View, {
		tag = "col auto-xy size-0-0 gap-small",
		onActivated = props.openPlayerProfile,
		stateLayer = { affordance = StateLayerAffordance.None },
	}, {
		PlayerTile = React.createElement(
			View,
			{ tag = "size-full-full aspect-1-1 bg-surface-100 clip", LayoutOrder = 1 },
			{
				React.createElement(PlayerTile, {
					tileSize = UDim2.fromScale(1, 1),
					thumbnail = props.user.thumbnail,
					title = "",
					subtitle = "",
					onActivated = props.openPlayerProfile,
					forwardedRef = props.playerTileRef,
					buttons = props.buttons,
					Selectable = false,
					openTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport()
						then OpenTypeSupport:getUserNameStylisticAlternative()
						else nil,
				}),
			}
		),

		TextColumn = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y gap-xxsmall", LayoutOrder = 2 },
			{
				Title = React.createElement(
					View,
					{ tag = "auto-y size-full-0" },
					{
						LoadingSkeleton = if not props.title
							then React.createElement(Skeleton, {
								Size = UDim2.new(1, 0, 0, tokens.Typography.TitleLarge.FontSize),
							})
							else nil,

						Title = props.title and React.createElement(
							View,
							{ tag = "row auto-y size-full-0 align-y-center ", LayoutOrder = 1 },
							{
								TitleText = React.createElement(Text, {
									tag = "text-truncate-end text-align-x-left auto-xy shrink content-default",
									fontStyle = tokens.Typography.TitleLarge,
									Text = props.title,
									LayoutOrder = 1,
									RichText = true,
								}),
								VerifiedBadge = props.isVerified and React.createElement(Text, {
									tag = "auto-xy content-default",
									fontStyle = tokens.Typography.TitleLarge,
									Text = VerifiedBadges.emoji.verified,
									LayoutOrder = 2,
									RichText = true,
								}),
								SubscriptionBadge = if FFlagEnableBlackbirdCheck and props.isRobloxSubscriber == true
									then React.createElement(Foundation.Icon, {
										name = Enums.IconName.RobloxPlus,
										size = Enums.IconSize.Small,
										style = tokens.Color.Content.Emphasis,
										LayoutOrder = 3,
									})
									else nil,
							}
						),
					}
				),

				Subtitle = React.createElement(
					View,
					{ tag = "row auto-y size-full-0", LayoutOrder = 2 },
					{
						LoadingSkeleton = if not props.subtitle or props.subtitle == "@"
							then React.createElement(Skeleton, {
								Size = UDim2.new(0.4, 0, 0, tokens.Typography.BodySmall.FontSize),
							})
							else nil,

						SubtitleText = props.subtitle and props.subtitle ~= "@" and React.createElement(Text, {
							tag = "text-truncate-end auto-xy text-align-x-left shrink content-default",
							fontStyle = tokens.Typography.BodySmall,
							Text = props.subtitle,
							LayoutOrder = 1,
							RichText = true,
						}),
						TCTextLabel = props.isTrustedConnection
							and props.subtitle
							and props.subtitle ~= "@"
							and React.createElement(Text, {
								tag = "content-default auto-xy text-align-x-left",
								LayoutOrder = 2,
								fontStyle = tokens.Typography.BodySmall,
								Text = " • " .. localization.trustedText,
							}),
					}
				),
				RelevancyContainer = React.createElement(
					View,
					{ tag = "size-full-0 row auto-y gap-xsmall align-x-left align-y-center", LayoutOrder = 3 },
					{
						ContextualPresence = props.relevancyInfo
							and props.relevancyInfo.text
							and React.createElement(PlayerContext, {
								fontStyle = style.Font.CaptionBody,
								icon = icon,
								iconColor = iconColor,
								iconSize = UDim2.fromOffset(12, 12),
								iconTransparency = iconTransparency,
								layoutOrder = 2,
								text = if props.relevancyInfo then props.relevancyInfo.text else nil,
								textColorStyle = textDefault,
								onActivated = props.openPlayerProfile,
								Selectable = false,
							}),
					}
				),
			}
		),
	})
end

return FriendTileWithTrustedIndicator