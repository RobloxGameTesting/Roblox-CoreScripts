local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ChatBubbleContainer = require(script.Parent.Bubble.ChatBubbleContainer)
local Constants = require(AppChat.Constants)
local Foundation = require(parent.Foundation)
local useScaledValue = Foundation.Hooks.useScaledValue
local GetTextSize = require(parent.Style).GetTextSize

local PlaceIdContainer = require(AppChat.Components.ChatConversation.ShareLinkComponents.GameCardComponents.PlaceIdContainer)

local GameCardContainer = require(AppChat.Components.ChatConversation.ShareLinkComponents.GameCardComponents.GameCardContainer)
local ShareLinkContainer = require(AppChat.Components.ChatConversation.ShareLinkComponents.ShareLinkContainer)
local ShareLinkV2Presentation = require(AppChat.Components.ChatConversation.ShareLinkComponents.ShareLinkV2Presentation)

local useShareLinkV2Presentation = require(AppChat.Components.ChatConversation.ShareLinkComponents.useShareLinkV2Presentation)
local PlainText = require(script.Parent.PlainText)
local ChatMessageContainerConstants = require(script.Parent.ChatMessageContainerConstants)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ChatBubbleEnum = require(script.Parent.Bubble.ChatBubbleEnum)
local RepliedToMarker = require(script.Parent.Bubble.RepliedToMarker)
local toMessageGroupShape = require(script.Parent.Grouping.toMessageGroupShape)

local isAssetCardClassification = require(AppChat.Components.ChatConversation.ShareLinkComponents.isAssetCardClassification)
local GetShareLinkV2Store = require(AppChat.Stores.GetShareLinkV2Store)

local FFlagAppChatShareLinkV2Fallbacks = require(AppChat.Flags.FFlagAppChatShareLinkV2Fallbacks)
local FFlagAppChatFullPlaintextBeforeGameCards = require(AppChat.Flags.FFlagAppChatFullPlaintextBeforeGameCards)

local FFlagAppChatIntrinsicAssetCardHeight = require(AppChat.Flags.FFlagAppChatIntrinsicAssetCardHeight)
local FFlagAppChatResolveShareLinkV2 = require(AppChat.Flags.FFlagAppChatResolveShareLinkV2)
local FFlagAppChatPlusReferralAssetCard = require(AppChat.Flags.FFlagAppChatPlusReferralAssetCard)
local FFlagAppChatMomentAssetCard = require(AppChat.Flags.FFlagAppChatMomentAssetCard)
local FFlagAppChatGameAssetCard = require(AppChat.Flags.FFlagAppChatGameAssetCard)
local FFlagAppChatGenericShareLinkCard = require(AppChat.Flags.FFlagAppChatGenericShareLinkCard)

local BUBBLE_PADDING = ChatMessageContainerConstants.BUBBLE_PADDING
local TEXT_BUBBLE_X_PADDING = ChatMessageContainerConstants.TEXT_BUBBLE_X_PADDING
local TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING = ChatMessageContainerConstants.TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING

local v = {
	additionalProps = {
		shareLink = nil,
		placeId = nil,
		universeId = nil,
		senderUserId = nil,
		onDetailsOpened = function() end,
		openGameDetailsPage = function() end,
	},
	hasTail = false,
	innerPadding = 0,
	isIncoming = false,
	isPending = true,
	isUnfiltered = false,
	isLastMessageInMessageGroup = false,
	maxWidth = 0,
	parentWidth = 0,
	wideMode = false,
}

local signal = Signals.createSignal(nil)

local function useRendersAssetCardView(shareLink)
	local linkId =
		if FFlagAppChatResolveShareLinkV2 and shareLink and shareLink.version == 2 then shareLink.linkId else nil

	local shareLinkV2Store = GetShareLinkV2Store(false)
	local fetchClassification = React.useMemo(function()
		return if linkId then shareLinkV2Store.getAndFetchClassification(linkId) else nil
	end, { shareLinkV2Store, linkId or "" })
	local signalState = SignalsReact.useSignalState(if fetchClassification then fetchClassification.data else signal)

	if linkId == nil then
		return FFlagAppChatGameAssetCard
	end
	return isAssetCardClassification(signalState)
end

local function renderAssetCardViewRow(props, card)
	return React.createElement(Foundation.View, {
		tag = "auto-xy",
		testId = "AssetCardRow",
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment =
				if props.isIncoming then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, ChatBubbleEnum.REPLIED_TO_MARKER_GAP),
		},
		LayoutOrder = props.LayoutOrder,
	}, {
		Card = React.createElement(
			Foundation.View,
			{ tag = "auto-xy", LayoutOrder = 1 },
			{ Card = card }
		),
		RepliedToMarker = if props.isRepliedTo
			then React.createElement(RepliedToMarker, {
				isIncoming = props.isIncoming,
				layoutOrder = if props.isIncoming then 0 else 2,
			})
			else nil,
	})
end

local function AssetCardTemp(p)
	local props = Cryo.Dictionary.union(v, p)

	local props2 = Cryo.Dictionary.union(v.additionalProps, props.additionalProps)

	local container
	if props2.shareLink then
		container = ShareLinkContainer
	else
		container = props2.placeId and PlaceIdContainer or GameCardContainer
	end

	local isPending = props.isPending

	local scaledValue = useScaledValue(Constants.GameCard.THUMBNAIL_WIDTH)
	local scaledValue2 = useScaledValue(Constants.GameCard.THUMBNAIL_HEIGHT + Constants.GameCard.FOOTER_HEIGHT)

	local shareLinkV2Presentation
	if FFlagAppChatShareLinkV2Fallbacks then
		local shareLink = props2.shareLink

		shareLinkV2Presentation = useShareLinkV2Presentation(if shareLink and shareLink.version == 2 then shareLink.linkId else nil)
	end

	local rendersAssetCardView = false
	local groupShape

	if
		FFlagAppChatPlusReferralAssetCard
		or FFlagAppChatMomentAssetCard
		or FFlagAppChatGameAssetCard
		or FFlagAppChatGenericShareLinkCard
	then
		rendersAssetCardView = useRendersAssetCardView(props2.shareLink)
		groupShape = React.useMemo(function()
			return toMessageGroupShape(
				props.hasTail,
				props.isLastMessageInMessageGroup,
				props.isRepliedTo,
				props.isIncoming
			)
		end, { props.hasTail, props.isLastMessageInMessageGroup, props.isRepliedTo, props.isIncoming })
	end

	if shareLinkV2Presentation == ShareLinkV2Presentation.Fallback then
		local url = props2.shareLink.url

		if FFlagAppChatFullPlaintextBeforeGameCards or url == nil then
			return nil
		end

		local x = props.parentWidth
			- (TEXT_BUBBLE_X_PADDING + BUBBLE_PADDING) * 2
			- (if props.wideMode then TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING else 0)
		local textSize = GetTextSize(url, props.textSize, props.font, Vector2.new(x, 10000))
		return Roact.createElement(PlainText, {
			text = url,
			font = props.font,
			textSize = props.textSize,
			innerPadding = props.innerPadding,
			maxWidth = textSize.X + BUBBLE_PADDING * 2,
			hasTail = props.hasTail,
			isIncoming = props.isIncoming,
			isPending = props.isPending,
			isUnfiltered = props.isUnfiltered,
			isRepliedTo = props.isRepliedTo,
			isPressed = props.isPressed,
			isLastMessageInMessageGroup = props.isLastMessageInMessageGroup,
			bubbleRef = props.bubbleRef,
			LayoutOrder = props.LayoutOrder,
			[Roact.Change.AbsoluteSize] = props[Roact.Change.AbsoluteSize],
		})
	end

	props2.isStartOfGroup = props.hasTail
	props2.isIncoming = props.isIncoming
	props2.isUnfiltered = props.isUnfiltered
	props2.isPending = props.isPending
	props2.isRepliedTo = props.isRepliedTo

	if rendersAssetCardView then
		return renderAssetCardViewRow(
			props,
			Roact.createElement(
				container,
				Cryo.Dictionary.join(props2, {
					groupShape = groupShape,
					mediaRef = props.bubbleRef,
				})
			)
		)
	end

	return Roact.createElement(
		ChatBubbleContainer,
		{
			hasTail = props.hasTail,
			isIncoming = props.isIncoming,
			isPending = isPending,
			isAssetCard = true,
			LayoutOrder = props.LayoutOrder,
			padding = 0,
			isLastMessageInMessageGroup = props.isLastMessageInMessageGroup or v.isLastMessageInMessageGroup,
			bubbleRef = props.bubbleRef,
			[Roact.Change.AbsoluteSize] = props[Roact.Change.AbsoluteSize],
		},
		{
			AssetCard = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = if FFlagAppChatIntrinsicAssetCardHeight
					then UDim2.fromOffset(scaledValue or 256, 0)
					else UDim2.fromOffset(
						scaledValue or 256,
						scaledValue2 or 208
					),
				AutomaticSize = Enum.AutomaticSize.XY,
			}, {
				Card = Roact.createElement(container, props2),
			}),
		}
	)
end

return AssetCardTemp