local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local DomLocators = require(AppChat.Utils.DomLocators)
local Squads = require(parent.Squads)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

local FFlagAppChatExtendConversationListRowDividers = require(AppChat.Flags.FFlagAppChatExtendConversationListRowDividers)
local FFlagAppChatRemoveConversationListDivider = require(AppChat.Flags.FFlagAppChatRemoveConversationListDivider)

local FFlagAppChatTimestampInSubtitleConversationRow = require(AppChat.Flags.FFlagAppChatTimestampInSubtitleConversationRow)

local ConversationFacePile = require(AppChat.Components.Cells.ConversationFacePile)
local ConversationRowSubtitle = require(script.Parent.ConversationRowSubtitle)
local useConversationRowPresentation = require(script.Parent.useConversationRowPresentation)

local SquadButtonSourceEnum = Squads.Enums.SquadButtonSourceEnum
local SquadComponentAccessWrapper = Squads.SquadComponentAccessWrapper
local SquadJoinButton = Squads.SquadJoinButton
local memo = React.memo(ConversationFacePile)

local function ConversationRow(props, callback)
	local conversationRowPresentation = useConversationRowPresentation({
		conversationId = props.conversationId,
		entryHeight = props.entryHeight,
		isSquadEnabled = props.isSquadEnabled,
		isWideMode = props.isWideMode,
		showBackground = props.showBackground,
		onActivated = props.onActivated,
		onSquadJoinButtonActivated = props.onSquadJoinButtonActivated,
		fireImpressionEvent = props.fireImpressionEvent,
		fireClickEvent = props.fireClickEvent,
	})
	local tokens = Foundation.Hooks.useTokens()

	local rowRef = conversationRowPresentation.rowRef
	local ref = React.useCallback(function(current)
		rowRef.current = current
		if type(callback) == "function" then
			callback(current)
		elseif callback ~= nil then
			callback.current = current
		end
	end, { callback, rowRef })

	if not conversationRowPresentation.hasConversation then
		return nil
	end

	local udim = UDim.new(0, conversationRowPresentation.pagePaddingLeft)
	local udim_2 = UDim.new(0, conversationRowPresentation.pagePaddingRight)
	local showBackground = conversationRowPresentation.showBackground

	return React.createElement(Foundation.View, {
		backgroundStyle = tokens.Color.None,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, conversationRowPresentation.entryHeight),
		testId = if FFlagDebugAppChatEnableDomLocators then conversationRowPresentation.testId else nil,
	}, {
		cell = React.createElement(Foundation.View, {
			Name = "cell",

			Size = if FFlagAppChatExtendConversationListRowDividers then nil else UDim2.fromScale(1, 1),
			tag = {
				["size-full"] = true,
				["bg-surface-0"] = showBackground,
			},
			backgroundStyle = if showBackground then nil else tokens.Color.None,
			selection = { Selectable = true },
			onActivated = conversationRowPresentation.onRowActivated,
			stateLayer =
				if showBackground then {
					affordance = Foundation.Enums.StateLayerAffordance.Background,
				} else nil,

			ref = ref,
		}, {
			debugCellContainer = if props.debugCellValue
				then React.createElement("Folder", {}, {
					debugCell = React.createElement("StringValue", { Value = props.debugCellValue }),
				})
				else nil,

			content = React.createElement(Foundation.View, {
				Size = if FFlagAppChatExtendConversationListRowDividers then nil else UDim2.fromScale(1, 1),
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
						facePile = React.createElement(memo, {
							conversationId = conversationRowPresentation.conversationId,
							onActivated = conversationRowPresentation.onRowActivated,
							participants = conversationRowPresentation.participants,
							localUserId = props.localUserId,
							selectable = false,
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
													Text = conversationRowPresentation.title,
													LayoutOrder = 1,
												}),
												subscriptionBadge = React.createElement(Foundation.View, {
													tag = "size-400-400",
													Name = "subscriptionBadge",
													LayoutOrder = 2,
													Visible = conversationRowPresentation.showSubscriptionBadge,
												}, {
													icon = React.createElement(Foundation.Icon, {
														name = Foundation.Enums.IconName.RobloxPlus,
														size = Foundation.Enums.IconSize.Small,
														style = tokens.Color.Content.Emphasis,
													}),
												}),
											}
										),

										subtitle = if FFlagAppChatTimestampInSubtitleConversationRow
											then nil
											else React.createElement(Foundation.Text, {
												tag = "size-full-0 auto-y text-body-small text-align-x-left text-truncate-end content-default",
												Text = conversationRowPresentation.subtitleText,
												LayoutOrder = 2,
											}),

										subtitleRow = if FFlagAppChatTimestampInSubtitleConversationRow
											then React.createElement(ConversationRowSubtitle, {
												subtitleText = conversationRowPresentation.subtitleText,
												timestampText = conversationRowPresentation.timestampText,
												LayoutOrder = 2,
											})
											else nil,
									}
								),

								rightContent = React.createElement(Foundation.View, {
									tag = "row align-y-center size-0-full auto-x",

									AutomaticSize = Enum.AutomaticSize.X,
									LayoutOrder = 2,
								}, {
									squadButton = if conversationRowPresentation.showSquadButton
										then React.createElement(
											Foundation.View,
											{ tag = "row align-x-right align-y-center auto-xy", LayoutOrder = 0 },
											{
												wrapper = React.createElement(
													SquadComponentAccessWrapper,
													{
														parentChannelId = conversationRowPresentation.conversationId,
													},
													{
														button = React.createElement(SquadJoinButton, {
															conversationId = conversationRowPresentation.conversationId,
															isFullWidth = false,
															isInCard = false,
															layoutOrder = 0,
															onActivated = conversationRowPresentation.onSquadActivated,
															Selectable = false,
															shouldAnimate = false,
															squadButtonSource = SquadButtonSourceEnum.ConversationEntry,
															squadLocation = conversationRowPresentation.squadLocation,
															testId = if FFlagDebugAppChatEnableDomLocators and conversationRowPresentation.locatorTitle
																then DomLocators.chatLandingConversationEntrySquadButton(
																	conversationRowPresentation.locatorTitle
																)
																else nil,
														}),
													}
												),
											}
										)
										else nil,

									timestampCluster = React.createElement(Foundation.View, {
										tag = "row align-y-center gap-xsmall auto-xy",
										Name = "timestampCluster",
										Visible = conversationRowPresentation.showTimestamp,
										LayoutOrder = 1,
									}, {
										timestamp = if FFlagAppChatTimestampInSubtitleConversationRow
											then nil
											else React.createElement(Foundation.Text, {
												tag = "auto-xy text-body-small content-default",
												Name = "timeStamp",
												Text = conversationRowPresentation.timestampText,
												LayoutOrder = 1,
											}),

										unreadDot = React.createElement(Foundation.View, {
											tag = "size-200-200 radius-circle bg-action-emphasis",
											Name = "unreadDot",
											Visible = conversationRowPresentation.showUnread,
											LayoutOrder = 2,
										}),
									}),
								}),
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

return React.memo(React.forwardRef(ConversationRow))