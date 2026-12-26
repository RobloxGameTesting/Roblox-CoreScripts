local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local DomLocators = require(AppChat.Utils.DomLocators)
local Squads = require(parent.Squads)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

local FFlagAppChatExtendConversationListRowDividers = require(AppChat.Flags.FFlagAppChatExtendConversationListRowDividers)
local FFlagAppChatRemoveConversationListDivider = require(AppChat.Flags.FFlagAppChatRemoveConversationListDivider)
local FFlagAppChatUseBindingConversationFacePile = require(AppChat.Flags.FFlagAppChatUseBindingConversationFacePile)

local FFlagAppChatTimestampInSubtitleConversationRow = require(AppChat.Flags.FFlagAppChatTimestampInSubtitleConversationRow)

local ConversationFacePile = require(AppChat.Components.Cells.ConversationFacePile)
local ConversationFacePileBinding = require(script.Parent.ConversationFacePileBinding)
local ConversationRowSubtitle = require(script.Parent.ConversationRowSubtitle)
local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)
local useIsRobloxSubscriberBinding = require(parent.UserProfiles).Hooks.useIsRobloxSubscriberBinding

local SquadButtonSourceEnum = Squads.Enums.SquadButtonSourceEnum
local SquadComponentAccessWrapper = Squads.SquadComponentAccessWrapper
local SquadJoinButton = Squads.SquadJoinButton
local memo = React.memo(ConversationFacePile)

local function SubscriptionBadge(props)
	local tokens = Foundation.Hooks.useTokens()

	return React.createElement(Foundation.View, {
		tag = "size-400-400",
		Name = "subscriptionBadge",
		LayoutOrder = 2,
		testId = "conversation-row-subscription-badge",
		Visible = props.visible,
	}, {
		icon = React.createElement(Foundation.Icon, {
			name = Foundation.Enums.IconName.RobloxPlus,
			size = Foundation.Enums.IconSize.Small,
			style = tokens.Color.Content.Emphasis,
		}),
	})
end

local function LegacySubscriptionBadgeHost(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local getOneToOneFriendIdFromConversationId = useGetOneToOneFriendIdFromConversationId(signalState.id)
	local visible = useIsRobloxSubscriberBinding(getOneToOneFriendIdFromConversationId)

	return React.createElement(SubscriptionBadge, { visible = visible })
end

local function LegacyConversationFacePileHost(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local signalState2 = SignalsReact.useSignalState(signalState.presentationSignal)

	return React.createElement(memo, {
		conversationId = signalState.id,
		onActivated = props.onActivated,
		localUserId = signalState2.localUserId,
		selectable = false,
	})
end

local function SquadButtonHost(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)

	return React.createElement(
		Foundation.View,
		{ tag = "row align-x-right align-y-center auto-xy", LayoutOrder = 0 },
		{
			wrapper = React.createElement(SquadComponentAccessWrapper, {
				parentChannelId = signalState.id,
			}, {
				button = React.createElement(SquadJoinButton, {
					conversationId = signalState.id,
					isFullWidth = false,
					isInCard = false,
					layoutOrder = 0,
					onActivated = props.onActivated,
					Selectable = false,
					shouldAnimate = false,
					squadButtonSource = SquadButtonSourceEnum.ConversationEntry,
					squadLocation = props.squadLocation,
					testId = if FFlagDebugAppChatEnableDomLocators and props.locatorTitle
						then DomLocators.chatLandingConversationEntrySquadButton(props.locatorTitle)
						else nil,
				}),
			}),
		}
	)
end

local function ConversationRowView(props)
	local tokens = Foundation.Hooks.useTokens()

	local udim = UDim.new(0, props.pagePaddingLeft)
	local udim_2 = UDim.new(0, props.pagePaddingRight)
	local showBackground = props.showBackground ~= false

	return React.createElement(Foundation.View, {
		backgroundStyle = tokens.Color.None,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, props.entryHeight),
		testId = if FFlagDebugAppChatEnableDomLocators then props.testId else nil,
	}, {
		cell = React.createElement(Foundation.View, {
			Name = "cell",
			tag = {
				["size-full"] = true,
				["bg-surface-0"] = showBackground,
			},
			backgroundStyle = if showBackground then nil else tokens.Color.None,
			selection = { Selectable = true },
			onActivated = props.onRowActivated,
			stateLayer =
				if showBackground then {
					affordance = Foundation.Enums.StateLayerAffordance.Background,
				} else nil,

			ref = props.rowRef,
		}, {
			debugCellContainer = if props.debugCellValue
				then React.createElement("Folder", {}, {
					debugCell = React.createElement("StringValue", { Value = props.debugCellValue }),
				})
				else nil,

			content = React.createElement(Foundation.View, {
				tag = "row align-y-center gap-small size-full",
				padding = {
					left = udim,
					right = if FFlagAppChatExtendConversationListRowDividers then nil else udim_2,
				},
			}, {
				avatar = React.createElement(
					Foundation.View,
					{ tag = "size-1000-1000", LayoutOrder = 0 },
					{
						facePile = if FFlagAppChatUseBindingConversationFacePile
							then React.createElement(ConversationFacePileBinding, {
								itemSignal = props.itemSignal,
							})
							else React.createElement(LegacyConversationFacePileHost, {
								itemSignal = props.itemSignal,
								onActivated = props.onRowActivated,
							}),
					}
				),

				body = React.createElement(
					Foundation.View,
					{ tag = "col fill size-0-full clip", Name = "body", LayoutOrder = 1 },
					{
						mainContent = React.createElement(
							Foundation.View,
							{
								tag = "row align-y-center fill gap-small size-full-0 clip",
								Name = "mainContent",
								LayoutOrder = 1,
								padding =
									if FFlagAppChatExtendConversationListRowDividers then {
										right = udim_2,
									} else nil,
							},
							{
								info = React.createElement(
									Foundation.View,
									{ tag = "col align-y-center fill gap-xxsmall size-0-full clip", LayoutOrder = 1 },
									{
										titleContainer = React.createElement(
											Foundation.View,
											{
												tag = "row align-y-center gap-xxsmall size-full-0 auto-y clip",
												Name = "titleContainer",
												LayoutOrder = 1,
											},
											{
												title = React.createElement(Foundation.Text, {
													tag = "shrink auto-xy text-title-large text-align-x-left text-truncate-split content-default",
													Name = "title",
													Text = props.title,
													LayoutOrder = 1,
												}),
												subscriptionBadge = if FFlagAppChatUseBindingConversationFacePile
													then React.createElement(SubscriptionBadge, {
														visible = props.showSubscriptionBadge,
													})
													else React.createElement(LegacySubscriptionBadgeHost, {
														itemSignal = props.itemSignal,
													}),
											}
										),

										subtitle = if FFlagAppChatTimestampInSubtitleConversationRow
											then nil
											else React.createElement(Foundation.Text, {
												tag = "size-full-0 auto-y text-body-small text-align-x-left text-truncate-end content-default",
												Text = props.subtitleText,
												LayoutOrder = 2,
											}),

										subtitleRow = if FFlagAppChatTimestampInSubtitleConversationRow
											then React.createElement(ConversationRowSubtitle, {
												subtitleText = props.subtitleText,
												timestampText = props.timestampText,
												LayoutOrder = 2,
											})
											else nil,
									}
								),

								rightContent = React.createElement(
									Foundation.View,
									{ tag = "row align-y-center size-0-full auto-x", LayoutOrder = 2 },
									{
										squadButton = if props.showSquadButton
											then React.createElement(SquadButtonHost, {
												itemSignal = props.itemSignal,
												locatorTitle = props.locatorTitle,
												onActivated = props.onSquadActivated,
												squadLocation = props.squadLocation,
											})
											else nil,

										timestampCluster = React.createElement(Foundation.View, {
											tag = "row align-y-center gap-xsmall auto-xy",
											Name = "timestampCluster",
											Visible = props.showTimestamp,
											LayoutOrder = 1,
										}, {
											timestamp = if FFlagAppChatTimestampInSubtitleConversationRow
												then nil
												else React.createElement(Foundation.Text, {
													tag = "auto-xy text-body-small content-default",
													Name = "timeStamp",
													Text = props.timestampText,
													LayoutOrder = 1,
													testId = "conversation-row-timestamp",
												}),

											unreadDot = React.createElement(Foundation.View, {
												tag = "size-200-200 radius-circle bg-action-emphasis",
												Name = "unreadDot",
												Visible = props.showUnread,
												LayoutOrder = 2,
											}),
										}),
									}
								),
							}
						),

						divider = if not FFlagAppChatRemoveConversationListDivider and not props.hideDivider
							then React.createElement(
								Foundation.View,
								{ tag = "size-full-0 auto-y", Name = "divider", LayoutOrder = 2 },
								{
									line = React.createElement(Foundation.Divider),
								}
							)
							else nil,
					}
				),
			}),
		}),
	})
end

return React.memo(ConversationRowView)