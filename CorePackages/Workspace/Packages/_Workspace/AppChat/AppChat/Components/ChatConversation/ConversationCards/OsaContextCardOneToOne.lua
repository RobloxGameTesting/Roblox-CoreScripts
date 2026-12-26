local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local Skeleton = Foundation.Skeleton

local useTokens = Foundation.Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useFoundationPresence = require(AppChat.Hooks.useFoundationPresence)

local FFlagAppChatContextCardNameLoadingShimmer = require(AppChat.Flags.FFlagAppChatContextCardNameLoadingShimmer)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagAppChatDiscloseUpdateSecondVersion = SharedFlags.FFlagAppChatDiscloseUpdateSecondVersion

local function fn(props, ref)
	local tokens = useTokens()
	local size = tokens.Size
	local foundationPresence = useFoundationPresence(props.userId)
	local localization = useLocalization({
		firstConversationWithThisUserHeadingText = not FFlagAppChatDiscloseUpdateSecondVersion
			and "Feature.Chat.Heading.SafeChattingWithThisUser"
			or "Feature.Chat.Heading.FirstConversationWithThisUser",

		firstConversationWithHeadingText = if not FFlagAppChatDiscloseUpdateSecondVersion
			then {
				"Feature.Chat.Heading.SafeChattingWithUsername",
				displayName = props.displayName,
			}
			else {
				"Feature.Chat.Heading.FirstConversationWith",
				displayName = props.displayName,
			},
		firstInteractionWithThisPersonHeadingText = "Feature.Chat.Heading.FirstInteractionWithThisPerson",
		firstInteractionWithHeadingText = {
			"Feature.Chat.Heading.FirstInteractionWith",
			displayName = props.displayName,
		},
		osaContextCardDescriptionText = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology()
			and "Feature.Chat.Description.InlineContextCardDescription"
			or "Feature.Chat.Description.OSAContextCardDescription",
		user = "Feature.Chat.Label.User",
	})

	local withHeadingText
	if UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() then
		withHeadingText = localization.firstConversationWithHeadingText
	else
		withHeadingText = localization.firstInteractionWithHeadingText
	end

	local headingText
	if UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() then
		headingText = localization.firstConversationWithThisUserHeadingText
	else
		headingText = localization.firstInteractionWithThisPersonHeadingText
	end

	if FFlagAppChatContextCardNameLoadingShimmer then
		local flag = not props.displayName and not props.hasError
		local flag2 = not props.username and not props.hasError
		local flag3 = not props.avatarThumbnail and not props.hasError
		local flag4 = not flag and not flag2 and not flag3

		return React.createElement(Foundation.View, {
			tag = "col align-x-center size-full-0 auto-y padding-xxlarge radius-large bg-shift-100 gap-xlarge",
			sizeConstraint = { MaxSize = Vector2.new(700, 500) },
		}, {
			AvatarContainer = React.createElement(Foundation.View, {
				tag = "col auto-xy bg-action-subtle align-x-center gap-medium radius-large padding-small",
				LayoutOrder = 1,
				onActivated = if flag4 then props.onAvatarActivated else nil,
			}, {
				AvatarCircle = if flag3
					then React.createElement(Skeleton, {
						Size = UDim2.new(0, size.Size_1200, 0, size.Size_1200),
						radius = Foundation.Enums.Radius.Circle,
						LayoutOrder = 1,
					})
					else React.createElement(
						Foundation.View,
						{ tag = "size-1200-1200", LayoutOrder = 1 },
						{
							React.createElement(UserTile, {
								userId = tostring(props.userId),
								layoutMode = LayoutMode.compact,
								userPresenceType = foundationPresence.presence,
								dontTruncateTitle = true,
								onActivated = props.onAvatarActivated,
								isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber else nil,
								selectable = if FFlagAppChatConsoleFocusFixes then false else nil,
							}),
						}
					),

				AvatarTextContainer = React.createElement(
					Foundation.View,
					{ tag = "col auto-xy align-x-center gap-xxsmall", LayoutOrder = 2 },
					{
						DisplayName = if flag then React.createElement(Skeleton, {
								Size = UDim2.new(0, size.Size_2500, 0, tokens.Typography.TitleMedium.FontSize),
								radius = Foundation.Enums.Radius.Large,
								LayoutOrder = 1,
							})
							elseif FFlagEnableBlackbirdCheck and props.isRobloxSubscriber and not props.hasError
							then React.createElement(
								Foundation.View,
								{ tag = "row auto-xy align-y-center gap-xsmall", LayoutOrder = 1 },
								{
									Name = React.createElement(Foundation.Text, {
										tag = "auto-xy",
										LayoutOrder = 1,
										Text = props.displayName,
										fontStyle = tokens.Typography.TitleMedium,
										textStyle = tokens.Color.Content.Emphasis,
									}),
									Badge = React.createElement(Foundation.Icon, {
										LayoutOrder = 2,
										name = Foundation.Enums.IconName.RobloxPlus,
										size = Foundation.Enums.IconSize.Small,
										style = tokens.Color.Content.Emphasis,
									}),
								}
							)
							else React.createElement(Foundation.Text, {
								tag = "auto-xy",
								LayoutOrder = 1,
								Text = if props.hasError then localization.user else props.displayName,
								fontStyle = tokens.Typography.TitleMedium,
								textStyle = tokens.Color.Content.Emphasis,
							}),

						Username = if flag2
							then React.createElement(Skeleton, {
								Size = UDim2.new(0, size.Size_2000, 0, tokens.Typography.BodySmall.FontSize),
								radius = Foundation.Enums.Radius.Large,
								LayoutOrder = 2,
							})
							else React.createElement(Foundation.Text, {
								tag = "auto-xy",
								LayoutOrder = 2,
								Text = if props.hasError then localization.user else props.username,
								fontStyle = tokens.Typography.BodySmall,
								textStyle = tokens.Color.Content.Muted,
							}),
					}
				),
			}),

			TextContainer = React.createElement(Foundation.View, {
				tag = "col align-x-center auto-xy",
				LayoutOrder = 2,
				ref = ref,
			}, {
				HeadingText = if flag
					then React.createElement(Skeleton, {
						Size = UDim2.new(
							0,
							size.Size_3000,
							0,
							tokens.Typography.TitleLarge.FontSize + tokens.Gap.XXSmall
						),
						radius = Foundation.Enums.Radius.Large,
						LayoutOrder = 1,
					})
					else React.createElement(Foundation.Text, {
						tag = "auto-xy text-wrap",
						LayoutOrder = 1,
						Text = if props.hasError then headingText else withHeadingText,
						fontStyle = tokens.Typography.TitleLarge,
						textStyle = tokens.Color.Content.Emphasis,
					}),

				DescriptionText = React.createElement(Foundation.Text, {
					tag = "auto-xy text-wrap",
					LayoutOrder = 2,
					Text = localization.osaContextCardDescriptionText,
					fontStyle = tokens.Typography.BodyLarge,
					textStyle = tokens.Color.Content.Default,
				}),
			}),
		})
	end
	local flag = (not props.displayName or not props.username or not props.avatarThumbnail) and not props.hasError

	if flag then
		return React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y",
			sizeConstraint = { MaxSize = Vector2.new(700, 500) },
		}, {
			React.createElement(Foundation.Skeleton, {
				Size = UDim2.new(1, 0, 0, 270),
				radius = Foundation.Enums.Radius.Large,
			}),
		})
	end
	return React.createElement(Foundation.View, {
		tag = "col align-x-center size-full-0 auto-y padding-xxlarge radius-large bg-shift-100 gap-xlarge",
		sizeConstraint = { MaxSize = Vector2.new(700, 500) },
	}, {
		AvatarContainer = if props.hasError
			then nil
			else React.createElement(Foundation.View, {
				tag = "col auto-xy bg-action-subtle align-x-center gap-medium radius-large padding-small",
				LayoutOrder = 1,
				onActivated = props.onAvatarActivated,
			}, {
				AvatarCircle = React.createElement(
					Foundation.View,
					{ tag = "size-1200-1200", LayoutOrder = 1 },
					{
						React.createElement(UserTile, {
							userId = tostring(props.userId),
							layoutMode = LayoutMode.compact,
							userPresenceType = foundationPresence.presence,
							dontTruncateTitle = true,
							onActivated = props.onAvatarActivated,
							isRobloxSubscriber = if FFlagEnableBlackbirdCheck then props.isRobloxSubscriber else nil,

							selectable = if FFlagAppChatConsoleFocusFixes then false else nil,
						}),
					}
				),

				AvatarTextContainer = React.createElement(
					Foundation.View,
					{ tag = "col auto-xy align-x-center", LayoutOrder = 2 },
					{
						DisplayName = if FFlagEnableBlackbirdCheck and props.isRobloxSubscriber
							then React.createElement(
								Foundation.View,
								{ tag = "row auto-xy align-y-center gap-xsmall", LayoutOrder = 1 },
								{
									Name = React.createElement(Foundation.Text, {
										tag = "auto-xy",
										LayoutOrder = 1,
										Text = props.displayName,
										fontStyle = tokens.Typography.TitleMedium,
										textStyle = tokens.Color.Content.Emphasis,
									}),
									Badge = React.createElement(Foundation.Icon, {
										LayoutOrder = 2,
										name = Foundation.Enums.IconName.RobloxPlus,
										size = Foundation.Enums.IconSize.Small,
										style = tokens.Color.Content.Emphasis,
									}),
								}
							)
							else React.createElement(Foundation.Text, {
								tag = "auto-xy",
								LayoutOrder = 1,
								Text = props.displayName,
								fontStyle = tokens.Typography.TitleMedium,
								textStyle = tokens.Color.Content.Emphasis,
							}),

						Username = React.createElement(Foundation.Text, {
							tag = "auto-xy",
							LayoutOrder = 2,
							Text = props.username,
							fontStyle = tokens.Typography.BodySmall,
							textStyle = tokens.Color.Content.Muted,
						}),
					}
				),
			}),

		TextContainer = React.createElement(Foundation.View, {
			tag = "col align-x-center auto-xy",
			LayoutOrder = 2,
			ref = ref,
		}, {
			HeadingText = React.createElement(Foundation.Text, {
				tag = "auto-xy text-wrap",
				LayoutOrder = 1,
				Text = if props.hasError then headingText else withHeadingText,
				fontStyle = tokens.Typography.TitleLarge,
				textStyle = tokens.Color.Content.Emphasis,
			}),

			DescriptionText = React.createElement(Foundation.Text, {
				tag = "auto-xy text-wrap",
				LayoutOrder = 2,
				Text = localization.osaContextCardDescriptionText,
				fontStyle = tokens.Typography.BodyLarge,
				textStyle = tokens.Color.Content.Default,
			}),
		}),
	})
end

return React.memo(React.forwardRef(fn))