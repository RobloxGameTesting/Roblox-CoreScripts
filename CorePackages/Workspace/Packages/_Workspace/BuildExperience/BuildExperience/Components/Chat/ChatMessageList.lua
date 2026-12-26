local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local chatConstants = require(BuildExperience.Chat.chatConstants)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local FFlagBuildChatCardCarousel = require(BuildExperience.Flags.FFlagBuildChatCardCarousel)
local FFlagBuildExperienceCompactEmptyState = require(BuildExperience.Flags.FFlagBuildExperienceCompactEmptyState)

local View = Foundation.View

local ChatHistoryLoadingState = require(script.Parent.ChatHistoryLoadingState)
local ChatMessageItem = require(script.Parent.ChatMessageItem)

local function ChatMessageList(props)
	local children = {}

	if #props.messages == 0 then
		local children2 = props.emptyState
		if props.isHistoryLoading then
			children2 = React.createElement(ChatHistoryLoadingState)
		end
		local tag = "col align-x-center align-y-center padding-large"

		if FFlagBuildChatCardCarousel and props.isEmptyStateUnpadded and not props.isHistoryLoading then
			tag = "col align-x-center align-y-center"
		elseif
			FFlagBuildExperienceCompactEmptyState
			and props.isEmptyStateBottomAligned
			and not props.isHistoryLoading
		then
			tag = "col align-x-center align-y-bottom padding-x-large padding-y-small"
		end
		if children2 ~= nil then
			children.EmptyState = React.createElement(View, {
				LayoutOrder = 0,
				Size = UDim2.fromScale(1, 1),
				tag = tag,
			}, children2)
		end
		return children
	end

	for i, message in props.messages do
		children[message.id or `Message{i}`] = React.createElement(ChatMessageItem, {
			message = message,
			LayoutOrder = i * chatConstants.MESSAGE_LAYOUT_ORDER_STRIDE,
			clockBinding = props.clockBinding,
			localToolActions = props.localToolActions,
			onPlaytest = props.onPlaytest,
			onPublish = props.onPublish,
			isPlaytestLoading = props.isPlaytestLoading,
			onAgentAdCampaignOfferSelected =
				if FFlagBuildAgentAdCampaignCard then props.onAgentAdCampaignOfferSelected else nil,

			isPageVisible = props.isPageVisible,
			scrollingFrameRef = props.scrollingFrameRef,
			isAgentAdCampaignCreateDisabled = props.isAgentAdCampaignCreateDisabled,
			getAgentAdCampaignCardState =
				if FFlagBuildAgentAdCampaignCard then props.getAgentAdCampaignCardState else nil,

			onAgentAdCampaignActive = if FFlagBuildAgentAdCampaignCard then props.onAgentAdCampaignActive else nil,
		})
	end

	return children
end

return ChatMessageList