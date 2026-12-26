local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local EventIngestService = game:GetService("EventIngestService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local types = require(AppChat.types)

local Constants = require(AppChat.Constants)
local constructGameThumbnailUrl = require(AppChat.Utils.constructGameThumbnailUrl)

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local eventStream = require(parent.Analytics).AnalyticsReporters.EventStream
local memo = React.memo
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useIsExternalNavigationAvailable = require(AppChat.Hooks.useIsExternalNavigationAvailable)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useMemo = React.useMemo
local useSignalState = require(parent.SignalsReact).useSignalState

local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "GameCardContainer")

local withLocalization = require(parent.Localization).withLocalization
local GameParams = require(parent.ExperienceService).GameParams
local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest

local apiFetchGameDetails = require(parent.GameDetailRodux).GameDetails.ApiFetchGameDetails
local apiFetchPlayabilityStatus = require(parent.PlayabilityRodux).PlayabilityStatus.ApiFetchPlayabilityStatus
local ReportAnEvent = require(script.Parent.ReportAnEvent)

local AppSessionService = require(parent.RoactServiceTags).AppSessionService
local SessionType = require(parent.RobloxAppSessionization).SessionType
local RoactServices = require(parent.RoactServices).RoactServices
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactAnalyticsCommonGameEvents = RoactServiceTags.RoactAnalyticsCommonGameEvents

local GameCardGroupable = require(script.Parent.GameCardGroupable)
local GameAssetCard = require(script.Parent.GameAssetCard)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)
local DataHydration = require(parent.DataHydration)
local RoundedVariant = require(AppChat.Enums.RoundedVariant)

local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local ChatConversationTelemetryEvents = require(script.Parent.Parent.Parent.ChatConversationTelemetryEvents)

local AppGame = RoactServices.AppGame
local ExperienceService = require(parent.ExperienceService).ExperienceService

local SetGamePlaySession = require(parent.RobloxAppSessionization).SetGamePlaySession

local HttpRequest = require(parent.HttpRequest)
local networkImpl = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		logger:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("GameCardContainerHttpRetryCount", 4) else nil,
})

local EnumScreens = require(AppChat.EnumScreens)
local defineFastFlag = game:DefineFastFlag("AppChatShutdownBeforeLaunch", false)
local FFlagAppChatEarlyTestingLinks = require(AppChat.Flags.FFlagAppChatEarlyTestingLinks)

local v = {
	networkImpl = networkImpl,
	eventStream = eventStream.new(RbxAnalyticsService),
	eventIngest = eventIngest.new(EventIngestService),
	placeId = nil,
	universeId = nil,
	conversationId = nil,
	luaChatPlayTogetherEnabled = nil,

	onDetailsOpened = function() end,

	onPlayButtonActivated = function(data)
		local placeId = data.placeId
		local senderUserId = data.senderUserId

		SetGamePlaySession(data.sessionService, SessionType.StructuralIdentifier.GamePlayFromChat, true)

		ReportAnEvent(data, "clickBtnFromLinkCardInChat", "touch")

		if placeId then
			local function fn(joinAttemptId: string?)
				data = Cryo.Dictionary.join(data, { joinAttemptId = joinAttemptId })
				ReportAnEvent(data, "gamePlayIntent", "PlayGameFromLinkCard")
			end

			local gameParams
			if FFlagAppChatEarlyTestingLinks and data.isEarlyTesting then
				gameParams = GameParams.fromParams({
					placeId = placeId,
					isEarlyTesting = true,
				})
			else
				gameParams = GameParams.fromParams({
					userId = senderUserId,
					placeId = placeId,
				})
			end
			if defineFastFlag then
				game:Shutdown()
			end
			ExperienceService:LaunchExperience(gameParams, "PlayGameFromLinkCard", fn)
		end
	end,

	openDetails = function(data)
		local universeId = data.universeId
		local placeId = data.placeId

		ReportAnEvent(data, "clickLinkCardInChat", "touch")
		data.onDetailsOpened()

		data.openGameDetailsPage(universeId, "LuaChatAssetCard")

		local reportOpenGameDetailFromChat = data.analytics and data.analytics.reportOpenGameDetailFromChat
		if reportOpenGameDetailFromChat then
			reportOpenGameDetailFromChat(placeId, data.conversationId, universeId, "GameDetailFromLinkCard")
		end
	end,
}

local function getGameDetails(p, universeId) -- 1 equivalent call inferred from this helper
	return p.GameDetails[universeId] or {}
end

local function getGamePlayabilityStatus(p, universeId) -- 1 equivalent call inferred from this helper
	return p.PlayabilityStatus[universeId] or {}
end

function GameCardContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	if not joined.universeId then
		assert("universeId does not exist", "universeId does not exist")
	end

	local details = useSelector(useCallback(function(p)
		return getGameDetails(p, joined.universeId) -- inferred equivalent call
	end, { joined.universeId }))

	local playabilityStatus = useSelector(useCallback(function(p)
		return getGamePlayabilityStatus(p, joined.universeId) -- inferred equivalent call
	end, { joined.universeId }))

	local gameThumbnail = constructGameThumbnailUrl(
		joined.placeId,
		Constants.GameCard.THUMBNAIL_WIDTH,
		Constants.GameCard.THUMBNAIL_HEIGHT
	)

	local gameIcon = `rbxthumb://type=GameIcon&id={joined.universeId}&w={150}&h={150}`

	local isExternalNavigationAvailable = useIsExternalNavigationAvailable({ EnumScreens.GameDetail })

	local placeId = joined.placeId or details.rootPlaceId
	local name = details.name
	local description = details.description or ""
	local price = details.price or 0

	local dispatch = useDispatch()
	local function fetchGameData(networkImpl, universeId)
		dispatch(apiFetchGameDetails.Fetch(networkImpl, { universeId }))
		dispatch(apiFetchPlayabilityStatus.Fetch(networkImpl, { universeId }))
	end

	local votesStore = DataHydration.Game.getVotesStore(false)

	local signal = Signals.createSignal(nil)
	local signal2 = Signals.createSignal("NotReady")

	local result = useMemo(function()
		if not joined.universeId then
			return {
				data = signal,
				status = signal2,
			}
		end

		local fetchVotes = votesStore.getAndFetchVotes({ joined.universeId })
		local fetchVote = fetchVotes[joined.universeId]

		return fetchVote or {
			data = signal,
			status = signal2,
		}
	end, { votesStore, joined.universeId })

	local signalState = useSignalState(result.data)
	local votesStatus = useSignalState(result.status)

	local gameRating = useMemo(function(): string
		if signalState and signalState.upVotes and signalState.downVotes then
			local sum = signalState.upVotes + signalState.downVotes
			if sum > 0 then
				return tostring(math.floor(signalState.upVotes / sum * 100)) .. "%"
			end
		end
		return "--"
	end, { signalState })

	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)

	useEffect(function()
		local universeId = joined.universeId

		if not universeId then
			return
		end

		fetchGameData(joined.networkImpl, universeId)
	end, { joined.universeId, joined.networkImpl })

	local callback = useCallback(function()
		telemetry.emit(ChatConversationTelemetryEvents.GameCardThumbnailClicked, {
			universeId = joined.universeId,
			placeId = placeId,
		})
		joined.openDetails(joined)
	end, { telemetry, joined.openDetails, joined.universeId, placeId })

	local callback2 = useCallback(function()
		telemetry.emit(ChatConversationTelemetryEvents.GameCardPlayButtonClicked, {
			universeId = joined.universeId,
			placeId = placeId,
		})
		joined.onPlayButtonActivated(joined)
	end, { telemetry, joined.onPlayButtonActivated, joined.universeId, placeId, joined.isEarlyTesting })

	local callback3 = useCallback(function()
		telemetry.emit(ChatConversationTelemetryEvents.GameCardMetadataClicked, {
			universeId = joined.universeId,
			placeId = placeId,
		})
		joined.openDetails(joined)
	end, { telemetry, joined.openDetails, joined.universeId, placeId })

	local function renderCard(props)
		local isLoading = not props.universeId
			or not props.gameName
			or not props.gameThumbnail
			or props.votesStatus == "NotReady"
			or not props.gamePlayerCount

		local onThumbnailActivated = if props.openDetails then callback else nil
		local onPlayButtonActivated = if props.onPlayButtonActivated then callback2 else nil
		local onMetadataActivated = if props.openDetails then callback3 else nil

		if props.groupShape then
			return React.createElement(GameAssetCard, {
				gameName = props.gameName,
				gameThumbnail = props.gameThumbnail,
				gameRating = props.gameRating,
				gamePlayerCount = props.gamePlayerCount,
				isLoading = isLoading,
				onPlayButtonActivated = onPlayButtonActivated,
				playButtonLabel = props.playButtonLabel,
				onThumbnailActivated = onThumbnailActivated,
				onMetadataActivated = onMetadataActivated,
				groupShape = props.groupShape,
				mediaRef = props.mediaRef,
				LayoutOrder = props.layoutOrder,
			})
		end

		local shouldShowPlayButton = false
		if props.isPlayButtonEnabled and props.playabilityStatus then
			shouldShowPlayButton = props.playabilityStatus.isPlayable == true
		end

		if FFlagAppChatEarlyTestingLinks and props.isPlayButtonEnabled and props.isEarlyTesting then
			shouldShowPlayButton = true
		end

		local thumbnailRoundedVariant
		if props.isStartOfGroup then
			thumbnailRoundedVariant = RoundedVariant.Top
		elseif props.isIncoming then
			thumbnailRoundedVariant = RoundedVariant.TopRight
		else
			thumbnailRoundedVariant = RoundedVariant.TopLeft
		end

		return React.createElement(GameCardGroupable, {
			gameName = props.gameName,
			gameDescription = props.gameDescription,
			gameThumbnail = props.gameThumbnail,
			gameRating = props.gameRating,
			gamePlayerCount = props.gamePlayerCount,
			thumbnailAspectRatio = 16 / 9,
			thumbnailRoundedVariant = thumbnailRoundedVariant,
			shouldShowPlayButton = shouldShowPlayButton,
			onPlayButtonActivated = onPlayButtonActivated,
			playButtonLabel = props.playButtonLabel,
			onThumbnailActivated = onThumbnailActivated,
			onMetadataActivated = onMetadataActivated,
			isRepliedTo = props.isRepliedTo,
			isIncoming = props.isIncoming,
			isPending = props.isPending,
			isLoading = isLoading,
			LayoutOrder = props.layoutOrder,
		})
	end

	return withLocalization({
		purchaseGameText = "Feature.GameDetails.Heading.PurchaseGame",
		viewDetailsText = "Feature.Chat.Action.ViewAssetDetails",
		playText = "Common.VisitGame.Label.Play",
		noDescriptionText = "Feature.Chat.Label.NoDescriptionYet",
		previewText = "Feature.ExperienceDetails.PlayButtonText.Playtest",
	})(function(p)
		local joined2 = Cryo.Dictionary.join(joined, {
			details = details,
			playabilityStatus = playabilityStatus,
			gameIcon = gameIcon,
			placeId = placeId,
			gameName = name,
			gameDescription = description,
			gamePrice = price,
			isPlayButtonEnabled = true,
			viewDetailsEnabled = isExternalNavigationAvailable[EnumScreens.GameDetail],
			fetchGameData = fetchGameData,
			gameThumbnail = gameThumbnail,
			gameRating = gameRating,
			gamePlayerCount = details.playing or 0,
			votesStatus = votesStatus,
			playButtonLabel = if FFlagAppChatEarlyTestingLinks and joined.isEarlyTesting then p.previewText else nil,
		})

		return renderCard(joined2)
	end)
end

return RoactServices.connect({
	game = AppGame,
	sessionService = AppSessionService,
	analytics = RoactAnalyticsCommonGameEvents,
})(memo(GameCardContainer))