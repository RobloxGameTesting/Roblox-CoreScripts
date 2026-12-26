local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildGameCards = require(parent.DataHydration.BuildGameCards)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local BuildChatCarouselTypes = require(script.Parent.BuildChatCarouselTypes)
local BuildChatGameCard = require(script.Parent.BuildChatGameCard)
local BuildEmptyState = require(BuildExperience.Components.BuildEmptyState.BuildEmptyState)
local FFlagBuildChatCardCarouselTelemetry = require(BuildExperience.Flags.FFlagBuildChatCardCarouselTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local View = Foundation.View

local BuildGameCardsStatus = BuildGameCards.BuildGameCardsStatus

local function readTelemetryGranularity(p) -- 4 equivalent calls inferred from this helper
	local current = if p ~= nil then p.current else nil
	return if current ~= nil then current() else {}
end

local function createGameCardsLoadCallback(isNextPage: boolean, telemetryGranularity) -- 3 equivalent calls inferred from this helper
	local startTime = os.clock()
	return function(succeeded, p)
		local elapsedMs = math.max(0, math.round((os.clock() - startTime) * 1000))
		sendBuildExperienceEvent("GAME_CARDS_LOAD", telemetryGranularity, {
			elapsedMs = tostring(elapsedMs),
			succeeded = tostring(succeeded),
			isNextPage = tostring(isNextPage),
			cardCount = if p ~= nil then tostring(#p.gameCards) else nil,
		})
	end
end

local function reportSwipe(telemetryGranularity, p, index: number, cardCount: number, previousIndex: number)
	local texts = {
		index = tostring(index),
		previousIndex = tostring(previousIndex),
		cardCount = tostring(cardCount),
	}
	if index == 1 then
		texts.cardType = "intro"
	elseif p.getStatus(false) == BuildGameCardsStatus.Loading then
		texts.cardType = "loading"
	else
		texts.cardType = "game"
		local card = p.getCards(false)[index - 1]
		if card ~= nil then
			texts.template = card.template
			texts.variant = card.variant
		end
	end
	sendBuildExperienceEvent("CHAT_CAROUSEL_SWIPE", telemetryGranularity, texts)
end

local function renderIntroCard()
	return React.createElement(
		View,
		{ tag = "col align-x-center align-y-center size-full" },
		{
			EmptyState = React.createElement(BuildEmptyState),
		}
	)
end

local function renderLoadingCard()
	return React.createElement(Skeleton, {
		radius = Radius.Large,
		testId = "BuildChatCarousel.LoadingCard",
	})
end

local function createGameCard(p, p2: number, callback, flag: boolean)
	local prompt = p.prompt
	return {
		key = `game{p2}`,
		render = function(p3)
			return React.createElement(BuildChatGameCard, {
				videoAssetId = p.videoAssetId,
				shouldLoadVideo = p3.distanceFromSelected <= 2,
				isPlaying = p3.isSelected and flag,
			})
		end,

		onSelected = if prompt ~= ""
			then function(callback2)
				callback(p)
				callback2(prompt)
			end
			else nil,
	}
end

local function useBuildChatCarouselCards(p, current, flag: boolean?, flag2: boolean?, current2)
	local v = p or BuildGameCards.getBuildGameCardsStore(false)
	local flag3 = flag ~= false
	local flag4 = flag2 ~= false

	local v2
	if FFlagBuildChatCardCarouselTelemetry then
		local ref = React.useRef(current2)
		ref.current = current2
		v2 = ref
	end

	local ref = React.useRef(current)
	ref.current = current
	local callback = React.useCallback(function(p)
		local current = ref.current
		if current ~= nil then
			current(p)
		end
	end, {})
	local signalState = SignalsReact.useSignalState(v.getCards)
	local signalState2 = SignalsReact.useSignalState(v.getStatus)

	React.useEffect(function()
		return function()
			v.reset()
		end
	end, { v })

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if not flag4 then
			return
		end
		if not ref2.current then
			ref2.current = true
			v.fetchInitialPage(if FFlagBuildChatCardCarouselTelemetry then {
				onSettled = createGameCardsLoadCallback(false, readTelemetryGranularity(v2)), -- inferred equivalent call
			} else nil)
		elseif signalState2 == BuildGameCardsStatus.Idle then
			v.ensureLoaded(if FFlagBuildChatCardCarouselTelemetry then {
				onSettled = createGameCardsLoadCallback(false, readTelemetryGranularity(v2)), -- inferred equivalent call
			} else nil)
		end
	end, { v, flag4, signalState2, v2 })

	local cards = React.useMemo(function()
		local result = {
			{
				key = "intro",
				render = renderIntroCard,
				onSelected = function(callback2)
					callback(nil)
					callback2("")
				end,
			},
		}
		if signalState2 == BuildGameCardsStatus.Loading then
			table.insert(result, {
				key = "loading",
				render = renderLoadingCard,
			})
		end
		for k, state in signalState do
			table.insert(result, createGameCard(state, k, callback, flag3))
		end
		return result
	end, { signalState, signalState2, callback, flag3 })

	local onSelectedIndexChanged = React.useCallback(function(index: number, cardCount: number, previousIndex: number?)
		if FFlagBuildChatCardCarouselTelemetry and previousIndex ~= nil then
			reportSwipe(
				readTelemetryGranularity(v2), -- inferred equivalent call
				v,
				index,
				cardCount,
				previousIndex
			)
		end
		if cardCount - index <= 5 then
			v.loadNextPage(if FFlagBuildChatCardCarouselTelemetry then {
				onSettled = createGameCardsLoadCallback(true, readTelemetryGranularity(v2)), -- inferred equivalent call
			} else nil)
		end
	end, { v, v2 })

	return {
		cards = cards,
		onSelectedIndexChanged = onSelectedIndexChanged,
	}
end

return useBuildChatCarouselCards