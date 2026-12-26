local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local adCampaignEligibilityTool = require(BuildExperience.Chat.adCampaignEligibilityTool)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)

local ChatTurnBlock = require(script.Parent.ChatTurnBlock)
local ChatUserMessage = require(script.Parent.ChatUserMessage)

local function ChatMessageItem(props)
	local message = props.message
	if message.kind == "user_message" then
		return React.createElement(ChatUserMessage, {
			message = message,
			LayoutOrder = props.LayoutOrder,
		})
	end

	return React.createElement(ChatTurnBlock, {
		turn = message,
		LayoutOrder = props.LayoutOrder,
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
		getAgentAdCampaignCardState = if FFlagBuildAgentAdCampaignCard then props.getAgentAdCampaignCardState else nil,
		onAgentAdCampaignActive = if FFlagBuildAgentAdCampaignCard then props.onAgentAdCampaignActive else nil,
	})
end

local function areUserImagesEqual(images, images2): boolean
	local images3 = images or {}
	local images4 = images2 or {}
	if #images3 ~= #images4 then
		return false
	end
	for k, image in images3 do
		local image2 = images4[k]
		if image2 == nil or image.capture ~= image2.capture or image.uri ~= image2.uri then
			return false
		end
	end
	return true
end

local function areResourceAttachmentsEqual(resourceAttachments, resourceAttachments2): boolean
	local resourceAttachments3 = resourceAttachments or {}
	local resourceAttachments4 = resourceAttachments2 or {}
	if #resourceAttachments3 ~= #resourceAttachments4 then
		return false
	end
	for k, resourceAttachment in resourceAttachments3 do
		local resourceAttachment2 = resourceAttachments4[k]
		if
			resourceAttachment2 == nil
			or resourceAttachment.type ~= resourceAttachment2.type
			or chatTypes.getResourceAttachmentUri(resourceAttachment) ~= chatTypes.getResourceAttachmentUri(resourceAttachment2)
		then
			return false
		end
		if
			resourceAttachment.type == "resource_link"
			and resourceAttachment2.type == "resource_link"
			and resourceAttachment.name ~= resourceAttachment2.name
		then
			return false
		end
	end

	return true
end

local function hasCampaignCard(message): boolean
	if message.turnState ~= nil and message.turnState.toolCalls ~= nil then
		for _, toolCall in message.turnState.toolCalls do
			if adCampaignEligibilityTool.isCompletedEligibilityToolCall(toolCall) then
				return true
			end
		end
	end
	return false
end

local function arePropsEqual(a, b)
	local message = a.message
	local message2 = b.message
	if message.id == nil or message.id ~= message2.id then
		return false
	end
	if message.kind ~= message2.kind then
		return false
	end
	if a.LayoutOrder ~= b.LayoutOrder then
		return false
	end
	if message2.kind == "user_message" then
		return message.text == message2.text
			and areUserImagesEqual(message.images, message2.images)
			and areResourceAttachmentsEqual(
				message.resourceAttachments,
				message2.resourceAttachments
			)
	end

	if a.isPlaytestLoading ~= b.isPlaytestLoading then
		return false
	end

	if FFlagBuildAgentAdCampaignCard and (hasCampaignCard(message) or hasCampaignCard(message2)) and (a.onAgentAdCampaignOfferSelected ~= b.onAgentAdCampaignOfferSelected or a.getAgentAdCampaignCardState ~= b.getAgentAdCampaignCardState or a.onAgentAdCampaignActive ~= b.onAgentAdCampaignActive or a.isPageVisible ~= b.isPageVisible or a.scrollingFrameRef ~= b.scrollingFrameRef or a.isAgentAdCampaignCreateDisabled ~= b.isAgentAdCampaignCreateDisabled) then
		return false
	end

	if message.isLatestPublishTurn ~= message2.isLatestPublishTurn then
		return false
	end
	local isDone = message.isDone == true
	local isDone2 = message2.isDone == true
	return isDone and isDone2
end

return React.memo(ChatMessageItem, arePropsEqual)