local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local MomentsTypes = require(parent.MomentsTypes)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local GameCardContainer = require(script.Parent.GameCardComponents.GameCardContainer)
local GameCardGroupable = require(script.Parent.GameCardComponents.GameCardGroupable)
local MomentShareCardContainer = require(script.Parent.MomentShareCard.MomentShareCardContainer)
local MomentAssetCard = require(script.Parent.MomentShareCard.MomentAssetCard)
local PlusReferralAssetCard = require(script.Parent.PlusReferralAssetCard.PlusReferralAssetCard)
local GenericShareLinkAssetCard = require(script.Parent.GenericShareLinkAssetCard.GenericShareLinkAssetCard)
local isAssetCardClassification = require(script.Parent.isAssetCardClassification)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)
local ShareLinkClassification = require(AppChat.Components.ChatConversation.Utils.RobloxUrlUtils.ShareLinkClassification)
local Constants = require(AppChat.Constants)
local ShareLinkV2Presentation = require(script.Parent.ShareLinkV2Presentation)
local getShareLinkV2Presentation = require(script.Parent.getShareLinkV2Presentation)
local result = require(AppChat.Logger):new(script.Name)

local useEffect = React.useEffect
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useScaledValue = Foundation.Hooks.useScaledValue

local GetShareLinkStore = require(AppChat.Stores.GetShareLinkStore)

local GetShareLinkV2Store = require(AppChat.Stores.GetShareLinkV2Store)

local FFlagAppChatResolveShareLinkV2 = require(AppChat.Flags.FFlagAppChatResolveShareLinkV2)
local FFlagAppChatMomentShareCard = require(AppChat.Flags.FFlagAppChatMomentShareCard)
local FFlagAppChatIntrinsicAssetCardHeight = require(AppChat.Flags.FFlagAppChatIntrinsicAssetCardHeight)
local FFlagAppChatShareLinkV2Fallbacks = require(AppChat.Flags.FFlagAppChatShareLinkV2Fallbacks)
local FFlagAppChatGenericShareLinkCard = require(AppChat.Flags.FFlagAppChatGenericShareLinkCard)

local v = table.freeze({
	direction = MessageGroupShape.Direction.Incoming,
	position = MessageGroupShape.Position.Only,
})

local function ShareLinkV1Container(props)
	local linkId = props.shareLink.linkId

	local linkType = props.shareLink.linkType
	local shareLinkStore = GetShareLinkStore(false)
	local signalState = useSignalState(shareLinkStore.getShareLinkMetadataComputed(linkId))

	local dispatch = useDispatch()
	useEffect(function()
		if signalState then
			result:warning("ShareLinkContainer: Missing linkId or linkType in props.")
		else
			shareLinkStore.fetchShareLinkMetadata(dispatch, linkId, linkType)
		end
	end, { linkId, linkType, signalState })

	return React.createElement(GameCardContainer, {
		universeId = if signalState then signalState.universeId else nil,
		placeId = if signalState then signalState.placeId else nil,
		conversationId = props.conversationId,
		senderUserId = props.senderUserId,
		onDetailsOpened = props.onDetailsOpened,
		openGameDetailsPage = props.openGameDetailsPage,
		networkImpl = props.networkImpl,
		eventStream = props.eventStream,
		eventIngest = props.eventIngest,
		luaChatPlayTogetherEnabled = props.luaChatPlayTogetherEnabled,
		isStartOfGroup = props.isStartOfGroup,
		isIncoming = props.isIncoming,
		isUnfiltered = props.isUnfiltered,
		isPending = props.isPending,
		isRepliedTo = props.isRepliedTo,
		groupShape = props.groupShape,
		mediaRef = props.mediaRef,
	})
end

local function ShareLinkV2Container(props)
	local linkId = props.shareLink.linkId
	local shareLinkV2Store = GetShareLinkV2Store(false)
	local fetchClassification = React.useMemo(function()
		return shareLinkV2Store.getAndFetchClassification(linkId)
	end, { shareLinkV2Store, linkId })
	local signalState = useSignalState(fetchClassification.data)

	local signalState2
	if FFlagAppChatIntrinsicAssetCardHeight and FFlagAppChatMomentShareCard then
		signalState2 = useSignalState(fetchClassification.status)
	end

	local scaledValue
	if FFlagAppChatIntrinsicAssetCardHeight and FFlagAppChatMomentShareCard then
		scaledValue = useScaledValue(Constants.GameCard.THUMBNAIL_HEIGHT + Constants.GameCard.FOOTER_HEIGHT)
	end

	local signalState3
	if FFlagAppChatShareLinkV2Fallbacks then
		signalState3 = useSignalState(fetchClassification.status)
	end

	if isAssetCardClassification(signalState) then
		local groupShape = props.groupShape or v
		if signalState and signalState.type == ShareLinkClassification.PlusReferral then
			return React.createElement(PlusReferralAssetCard, {
				referrerId = signalState.referrerId,
				groupShape = groupShape,
				mediaRef = props.mediaRef,
			})
		end
		if signalState and signalState.type == ShareLinkClassification.Moment then
			return React.createElement(MomentAssetCard, {
				momentId = signalState.momentId,
				targetIdType = signalState.targetIdType,
				openMomentsDeepLink = props.openMomentsDeepLink,
				groupShape = groupShape,
				mediaRef = props.mediaRef,
			})
		end
		if
			FFlagAppChatGenericShareLinkCard
			and signalState
			and signalState.type == ShareLinkClassification.Unhandled
			and props.shareLink.url
		then
			return React.createElement(GenericShareLinkAssetCard, {
				linkId = linkId,
				url = props.shareLink.url,
				linkType = signalState.linkType,
				preview = signalState.preview,
				isInvalid = false,
				groupShape = groupShape,
				mediaRef = props.mediaRef,
			})
		end
		if
			FFlagAppChatGenericShareLinkCard
			and signalState
			and signalState.type == ShareLinkClassification.Invalid
			and props.shareLink.url
		then
			return React.createElement(GenericShareLinkAssetCard, {
				linkId = linkId,
				url = props.shareLink.url,
				linkType = signalState.linkType,
				isInvalid = true,
				status = signalState.status,
				groupShape = groupShape,
				mediaRef = props.mediaRef,
			})
		end
	end

	if FFlagAppChatMomentShareCard and signalState and signalState.type == ShareLinkClassification.Moment then
		return React.createElement(MomentShareCardContainer, {
			momentId = signalState.momentId,
			targetIdType = signalState.targetIdType,
			openMomentsDeepLink = props.openMomentsDeepLink,
			isStartOfGroup = props.isStartOfGroup,
			isIncoming = props.isIncoming,
			LayoutOrder = props.LayoutOrder,
		})
	end

	if
		FFlagAppChatShareLinkV2Fallbacks
		and getShareLinkV2Presentation(signalState, signalState3) == ShareLinkV2Presentation.Loading
	then
		return React.createElement(GameCardGroupable, {
			isLoading = true,
			gameName = "",
			gameThumbnail = "",
		})
	end

	if
		FFlagAppChatIntrinsicAssetCardHeight
		and FFlagAppChatMomentShareCard
		and signalState2 == DataHydration.DataStatus.NotReady
	then
		return React.createElement(Foundation.View, {
			Size = UDim2.fromOffset(0, scaledValue),
			testId = "ShareLinkPendingCard",
			LayoutOrder = props.LayoutOrder,
		})
	end

	return nil
end

local function ShareLinkContainer(props)
	if FFlagAppChatResolveShareLinkV2 and props.shareLink.version == 2 then
		return React.createElement(ShareLinkV2Container, props)
	end
	return React.createElement(ShareLinkV1Container, props)
end

return ShareLinkContainer