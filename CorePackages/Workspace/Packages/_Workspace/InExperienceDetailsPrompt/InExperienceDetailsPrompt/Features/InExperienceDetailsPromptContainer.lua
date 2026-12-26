local ContextActionService = game:GetService("ContextActionService")
local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game
local VotesUtils = Game.VotesUtils

local DiscoveryTypes = require(parent.DiscoveryTypes)
local EnumGameDetailErrorTypes = DiscoveryTypes.EnumGameDetailErrorTypes

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local fireInExperienceDetailsPromptClosedEvent = DiscoveryAnalytics.Events.fireInExperienceDetailsPromptClosedEvent

local fireInExperienceDetailsPromptPlayButtonClickedEvent = DiscoveryAnalytics.Events.fireInExperienceDetailsPromptPlayButtonClickedEvent
local fireInExperienceDetailsPromptLoadedEvent = DiscoveryAnalytics.Events.fireInExperienceDetailsPromptLoadedEvent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local InExperienceDetailsPrompt2 = require(script.Parent.InExperienceDetailsPrompt)
local FFlagLuaAppIedpOverlayAndNavigationFix = require(parent.SharedFlags).FFlagLuaAppIedpOverlayAndNavigationFix
local FFlagLuaAppIedpFixPlayButton = require(parent.SharedFlags).FFlagLuaAppIedpFixPlayButton
local text = FFlagLuaAppIedpOverlayAndNavigationFix and "InExperienceDetailsPromptClose" or nil

local function getGameDetailErrorType(gameInfoRetrievalStatus, signalState) -- 1 equivalent call inferred from this helper
	if gameInfoRetrievalStatus == DataHydration.DataStatus.Failed then
		return EnumGameDetailErrorTypes.NetworkError
	end

	if signalState and signalState.isUnavailable == true then
		return EnumGameDetailErrorTypes.ExperienceUnavailable
	end

	return nil
end

local function InExperienceDetailsPromptContainer(props)
	local gameInfoStore = Game.getGameInfoStore(false)
	local ageRecommendationStore = Game.getAgeRecommendationStore(false)
	local playabilityStore = Game.getPlayabilityStore(false)
	local votesStore = Game.getVotesStore(false)

	local fetchGameInfo = gameInfoStore.getAndFetchGameInfo(props.universeId)
	local fetchAgeRecommendation = ageRecommendationStore.getAndFetchAgeRecommendation(props.universeId)
	local fetchPlayability = playabilityStore.getAndFetchPlayability(props.universeId)
	local fetchVote = votesStore.getAndFetchVote(props.universeId)

	local signalState = SignalsReact.useSignalState(fetchGameInfo.data)
	local ageRecommendation = SignalsReact.useSignalState(fetchAgeRecommendation.data)
	local playability = SignalsReact.useSignalState(fetchPlayability.data)
	local signalState2 = SignalsReact.useSignalState(fetchVote.data)

	local gameInfoRetrievalStatus = SignalsReact.useSignalState(fetchGameInfo.status)
	local playabilityRetrievalStatus = SignalsReact.useSignalState(fetchPlayability.status)

	local rootPlaceId = if signalState and signalState.rootPlaceId then tonumber(signalState.rootPlaceId) else nil
	local gameDetailErrorType = getGameDetailErrorType(gameInfoRetrievalStatus, signalState) -- inferred equivalent call
	local focusRootRef = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isIsolated = true,
		isAutoFocusRoot = true,
	})

	local onJoin = React.useCallback(
		function()
			if props.onJoin then
				props.onJoin(rootPlaceId)
			end
			if rootPlaceId then
				fireInExperienceDetailsPromptClosedEvent({
					targetUniverseId = props.universeId,
					targetRootPlaceId = rootPlaceId,
					closeReason = Enum.PromptExperienceDetailsResult.TeleportAttempted.Name,
					isFullyLoaded = gameInfoRetrievalStatus ~= DataHydration.DataStatus.NotReady
						and playabilityRetrievalStatus ~= DataHydration.DataStatus.NotReady,
					isPlayable = playability and playability.isPlayable,
					playabilityStatus = playability and playability.playabilityStatus,
					gameInfoErrorType = gameDetailErrorType,
				})
			end
			fireInExperienceDetailsPromptPlayButtonClickedEvent({
				targetUniverseId = props.universeId,
				targetRootPlaceId = rootPlaceId,
				playabilityRetrievalStatus = playabilityRetrievalStatus,
			})
		end,
		{
			props.onClose,
			rootPlaceId,
			props.universeId,
			gameInfoRetrievalStatus,
			playabilityRetrievalStatus,
			playability,
			gameDetailErrorType,
			props.onJoin,
		}
	)

	local isPlayable = playability and playability.isPlayable
	local playabilityStatus = playability and playability.playabilityStatus

	local onClose = React.useCallback(
		function()
			props.onClose()
			fireInExperienceDetailsPromptClosedEvent({
				targetUniverseId = props.universeId,
				targetRootPlaceId = rootPlaceId,
				gameInfoErrorType = gameDetailErrorType,
				closeReason = Enum.PromptExperienceDetailsResult.PromptClosed.Name,
				isPlayable = isPlayable,
				playabilityStatus = playabilityStatus,
				isFullyLoaded = gameInfoRetrievalStatus ~= DataHydration.DataStatus.NotReady
					and playabilityRetrievalStatus ~= DataHydration.DataStatus.NotReady,
			})
		end,
		{
			props.onClose,
			props.universeId,
			rootPlaceId,
			gameDetailErrorType,
			isPlayable,
			playabilityStatus,
			gameInfoRetrievalStatus,
			playabilityRetrievalStatus,
		}
	)

	local ref
	if FFlagLuaAppIedpOverlayAndNavigationFix then
		ref = React.useRef(nil)

		React.useEffect(function()
			local function fn(a, b)
				if a == text and b == Enum.UserInputState.Begin then
					if ref.current and ref.current.close then
						ref.current.close()
					else
						DiscoveryEventErrorLogger.reportError(
							"InExperienceDetailsPromptCloseError",
							"SheetRef containing close function is not defined",
							{ sheetRef = ref, universeId = props.universeId }
						)
					end
				end

				return Enum.ContextActionResult.Pass
			end

			ContextActionService:BindCoreAction(
				text,
				fn,
				false,
				Enum.KeyCode.ButtonB,
				Enum.KeyCode.Escape,
				Enum.KeyCode.ButtonStart
			)

			return function()
				ContextActionService:UnbindCoreAction(text)
			end
		end, { props.universeId })
	end

	local ref2 = React.useRef(false)
	React.useEffect(
		function()
			if
				not ref2.current
				and gameInfoRetrievalStatus ~= DataHydration.DataStatus.NotReady
				and playabilityRetrievalStatus ~= DataHydration.DataStatus.NotReady
			then
				fireInExperienceDetailsPromptLoadedEvent({
					targetUniverseId = props.universeId,
					gameInfoRetrievalStatus = gameInfoRetrievalStatus,
					playabilityRetrievalStatus = playabilityRetrievalStatus,
					targetRootPlaceId = rootPlaceId,
					isPlayable = isPlayable,
					playabilityStatus = playabilityStatus,
					gameInfoErrorType = gameDetailErrorType,
				})
				ref2.current = true
			end
		end,
		{
			props.universeId,
			gameInfoRetrievalStatus,
			playabilityRetrievalStatus,
			rootPlaceId,
			isPlayable,
			playabilityStatus,
			gameDetailErrorType,
		}
	)

	return React.createElement(InExperienceDetailsPrompt2, {
		name = signalState and signalState.name,
		imageUri = signalState and `rbxthumb://type=GameIcon&id={props.universeId}&w=150&h=150`,
		creator = signalState and signalState.creator,
		ageRecommendation = ageRecommendation,
		rating = signalState2 and VotesUtils.getRatingDisplayText(signalState2),
		playability = playability,
		errorType = gameDetailErrorType,
		rootPlaceId = if FFlagLuaAppIedpFixPlayButton then rootPlaceId else nil,
		onJoin = onJoin,
		onClose = onClose,
		focusRootRef = focusRootRef,
		sheetRef = if FFlagLuaAppIedpOverlayAndNavigationFix then ref else nil,
		playabilityRetrievalStatus = playabilityRetrievalStatus,
	})
end

return InExperienceDetailsPromptContainer