local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Logger = require(script.Parent.Logger)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useCallback = React.useCallback
local memo = React.memo
local images = require(parent.UIBlox).App.ImageSet.Images
local useTextSizeOffset = require(parent.UIBlox).Core.Style.useTextSizeOffset

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local SectionHeader = require(script.Parent.SectionHeader)
local GroupNameEntryCell = require(script.Parent.GroupNameEntryCell)
local AddFriendsEntry = require(script.Parent.AddFriendsEntry)
local ParticipantList = require(script.Parent.ParticipantList)
local LeaveGroupCell = require(script.Parent.LeaveGroupCell)
local testStyle = require(AppChat.SocialLibraries).Components.TestStyle
local ConversationTypeCell = require(script.Parent.UnfilteredThreads.ConversationTypeCell)
local CreateUnfilteredChatCell = require(script.Parent.UnfilteredThreads.CreateUnfilteredChatCell)

local useIsAppChatVerticallyConstrained = require(AppChat.App.Hooks.useIsAppChatVerticallyConstrained)
local defineFastFlag = game:DefineFastFlag("AppChatDetailsPageAutomaticCanvasSize", false)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)

local useIsChatUserMessagesEnabled = require(AppChat.Hooks.useIsChatUserMessagesEnabled)

local v = {
	participants = {},
	localUserId = nil,
	conversation = nil,
	conversationId = nil,
	isGroupConversation = false,
	topBarHeight = 0,
	shouldShowCreateUnfilteredChat = false,
	shouldHideGroupChatFunctionality = false,
	shouldShowAddFriends = true,
	shouldShowConversationTypeInfo = true,

	navigateBack = function() end,
	conversationTitle = "PlaceholderTitle",
	pageHeaderText = "localizedText.ChatDetails",
	generalText = "localizedText.General",
	membersText = "localizedText.Members",
	addFriendsText = "localizedText.AddFriends",
	leaveGroupText = "localizedText.LeaveGroup",
	onlinePresenceText = "localizedText.OnlineText",
	offlinePresenceText = "localizedText.OfflineText",
	conversationTypeHeaderText = "Expressive Chat Features",
	conversationTypeText = "localizedText.ConversationTypeText",
	createUnfilteredChatText = "Create new chat without filters",
	createUnfilteredChatSubTitleText = "All members of this conversation will be invited, but some are not eligible to join.",

	onGroupNameEntryCellActivated = function(_)
		Logger:warning("onGroupNameEntryCellActivated was not passed to ChatDetailsPage")
	end,
	onAddFriendsCellActivated = function(_)
		Logger:warning("onAddFriendsCellActivated was not passed to ChatDetailsPage")
	end,
	onLeaveGroupCellActivated = function(_)
		Logger:warning("onLeaveGroupCellActivated was not passed to ChatDetailsPage")
	end,
	onParticipantCellActivated = function(_, _)
		Logger:warning("onParticipantCellActivated was not passed to ChatDetailsPage")
	end,
	onConversationTypeIconActivated = function(_)
		Logger:warning("onConversationTypeIconActivated was not passed to ChatDetailsPage")
	end,
	onCreateUnfilteredChatCellActivated = function(_)
		Logger:warning("onCreateUnfilteredChatCellActivated was not passed to ChatDetailsPage")
	end,
	LayoutOrder = 0,

	style = Cryo.Dictionary.join(testStyle, {
		Tokens = {
			Color = { None = {} },
			Size = { Size_0 = 0 },
		},
	}),
}

function ChatDetailsPage(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = joined.style
	local textSizeOffset = useTextSizeOffset()
	local tokens = useTokens()

	local sum = tokens.Size.Size_1200 + 2 * textSizeOffset

	local isAppChatVerticallyConstrained = useIsAppChatVerticallyConstrained()
	local v2 = {
		ChatGroupHeader = {
			marginTop = style.Tokens.Size.Size_0,
			marginBottom = style.Tokens.Size.Size_0,
		},
		MembersHeader = {
			marginTop = style.Tokens.Size.Size_0,
			marginBottom = style.Tokens.Size.Size_0,
		},
		GroupNameEntryCell = { paddingBottom = style.Tokens.Size.Size_0 },
	}

	local function onActivated()
		joined.onGroupNameEntryCellActivated(joined.conversation)
	end

	local function onActivated2()
		joined.onAddFriendsCellActivated(joined.conversation)
	end

	local function onActivated3()
		joined.onLeaveGroupCellActivated(joined.conversation)
	end

	local function onEntryActivated(p, p2)
		Logger:info("onParticipantCellActivated: {}", p.id)
		if p.isLocalUser then
			return
		end

		joined.onParticipantCellActivated(p.id, p2)
	end

	local onActivated4 = useCallback(function()
		joined.onCreateUnfilteredChatCellActivated(joined.conversation)
	end, { joined.conversation })

	local callback = useCallback(function(_, swipeDirection, p)
		if not joined.wideMode and swipeDirection == Enum.SwipeDirection.Right and p == 1 then
			joined.navigateBack()
		end
	end)

	local count = 0
	for _, _ in pairs(joined.participants) do
		count += 1
	end

	local isChatUserMessagesEnabled = useIsChatUserMessagesEnabled()
	local shouldShowAddFriends = joined.shouldShowAddFriends

	local v3 = if shouldShowAddFriends then count + 1 else count
	local yOffset = v3 * sum

	local sum2 = yOffset + 8 * sum

	local flag = not isChatUserMessagesEnabled

	return React.createElement("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BorderSizePixel = 0,
		LayoutOrder = joined.LayoutOrder,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		Transparency = style.Tokens.Color.None.Transparency,
		[React.Event.TouchSwipe] = callback,
		Selectable = false,
	}, {
		ScrollingContent = React.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			CanvasSize = UDim2.new(
				1,
				0,
				0,
				if defineFastFlag then 0 else sum2
			),
			AutomaticCanvasSize = if defineFastFlag then Enum.AutomaticSize.Y else nil,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			LayoutOrder = joined.LayoutOrder,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Selectable = false,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			ChatGroupHeader = joined.isGroupConversation and React.createElement(SectionHeader, {
				marginTop = if isAppChatVerticallyConstrained then v2.ChatGroupHeader.marginTop else 20,
				marginBottom = if isAppChatVerticallyConstrained then v2.ChatGroupHeader.marginBottom else nil,
				LayoutOrder = 1,
				Text = joined.chatGroupText,
				style = joined.style,
			}),

			GroupNameEntryCell = joined.isGroupConversation and React.createElement(GroupNameEntryCell, {
				LayoutOrder = 2,
				groupNameText = joined.conversationTitle,
				iconImage = images["icons/actions/edit/edit"],
				isDisabled = joined.shouldHideGroupChatFunctionality or flag,
				cellHeight = sum,
				paddingBottom = if isAppChatVerticallyConstrained then v2.GroupNameEntryCell.paddingBottom else nil,
				onActivated = onActivated,
				style = joined.style,
			}),

			MembersHeader = React.createElement(SectionHeader, {
				LayoutOrder = 3,
				marginTop = if isAppChatVerticallyConstrained then v2.MembersHeader.marginTop else 14,
				marginBottom = if isAppChatVerticallyConstrained then v2.MembersHeader.marginBottom else 8,
				Text = joined.membersText,
				style = joined.style,
			}),

			MembersFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, yOffset),
				BackgroundColor3 = style.Theme.BackgroundDefault.Color,
				BackgroundTransparency = style.Tokens.Color.None.Transparency,
				BorderSizePixel = 0,
				LayoutOrder = 4,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Top,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				AddFriendsCell = if shouldShowAddFriends
					then React.createElement(AddFriendsEntry, {
						LayoutOrder = 1,
						Text = joined.addFriendsText,
						iconImage = images["icons/actions/edit/add"],
						cellHeight = sum,
						onActivated = onActivated2,
						style = joined.style,
					})
					else nil,

				ParticipantList = React.createElement(ParticipantList, {
					activeParticipantId = joined.activeParticipantId,
					LayoutOrder = 2,
					entries = joined.participants,
					entryHeight = sum,
					onlinePresenceText = joined.onlinePresenceText,
					offlinePresenceText = joined.offlinePresenceText,
					childWidth = 120,

					onEntryActivated = onEntryActivated,
				}),
			}),

			LeaveGroupCell = joined.isGroupConversation and React.createElement(LeaveGroupCell, {
				LayoutOrder = 5,
				leaveGroupText = joined.leaveGroupText,
				iconImage = images["icons/controls/vehicle/exit"],
				cellHeight = sum,
				onActivated = onActivated3,
				style = joined.style,
				testId = if FFlagDebugAppChatEnableDomLocators
					then DomLocators.chatDetailsListActionButton("leaveGroup")
					else nil,
			}),

			ConversationTypeHeader = if isChatUserMessagesEnabled
				then React.createElement(SectionHeader, {
					LayoutOrder = 6,
					marginTop = 26,
					Text = joined.conversationTypeHeaderText,
					style = joined.style,
				})
				else nil,

			ConversationTypeCell = if isChatUserMessagesEnabled
				then React.createElement(ConversationTypeCell, {
					layoutOrder = 7,
					bodyText = joined.conversationTypeText,
					iconImage = images["icons/actions/info"],
					onIconActivated = joined.onConversationTypeIconActivated,
					shouldShowIcon = joined.shouldShowConversationTypeInfo,
					style = joined.style,
				})
				else nil,

			CreateUnfilteredChatCell = if isChatUserMessagesEnabled and joined.shouldShowCreateUnfilteredChat
				then React.createElement(CreateUnfilteredChatCell, {
					layoutOrder = 8,
					bodyText = joined.createUnfilteredChatText,
					subTitleText = joined.createUnfilteredChatSubTitleText,
					iconImage = images["icons/actions/edit/copy"],
					cellHeight = sum,
					isLoading = joined.isCreateUnfilteredChatLoading,
					conversationId = joined.conversationId,

					onActivated = onActivated4,
					style = joined.style,
				})
				else nil,
		}),
	})
end

return memo(ChatDetailsPage)