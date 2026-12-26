local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useSignalState = require(parent.SignalsReact).useSignalState
local getPlaceDetailsStore = require(parent.DataHydration.PlaceDetails).getPlaceDetailsStore
local DataStatus = require(parent.DataHydration).DataStatus

local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "PlaceIdContainer")

local GameCardGroupable = require(script.Parent.GameCardGroupable)
local GameCardContainer = require(script.Parent.GameCardContainer)
local GameCardError = require(script.Parent.GameCardError)
local GameAssetCard = require(script.Parent.GameAssetCard)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)

local FFlagAppChatInvalidGameLinkCard = require(AppChat.Flags.FFlagAppChatInvalidGameLinkCard)

local HttpRequest = require(parent.HttpRequest)
local networkImpl = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		logger:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount = if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("PlaceIdContainerHttpRetryCount", 4) else nil,
})

local v = { networkImpl = networkImpl }

local function usePlaceUniverseId(placeId: string)
	local placeDetailsStore = getPlaceDetailsStore(false)
	local fetchPlaceDetails = React.useMemo(function()
		return placeDetailsStore.getAndFetchPlaceDetails(placeId)
	end, { placeDetailsStore, placeId })
	local signalState = useSignalState(fetchPlaceDetails.data)
	local signalState2 = useSignalState(fetchPlaceDetails.status)

	local universeId = if signalState then signalState.universeId else nil
	local isFailed = signalState2 == DataStatus.Failed or signalState2 == DataStatus.Ready and universeId == nil
	return universeId, isFailed
end

function PlaceIdContainer(p)
	local joined = Cryo.Dictionary.join(v, p)

	local universeId, isFailed = usePlaceUniverseId(joined.placeId)

	if not universeId and joined.groupShape then
		return React.createElement(GameAssetCard, {
			isLoading = true,
			isError = FFlagAppChatInvalidGameLinkCard and isFailed,
			groupShape = joined.groupShape,
			mediaRef = joined.mediaRef,
		})
	end

	if not universeId then
		if FFlagAppChatInvalidGameLinkCard and isFailed then
			return React.createElement(GameCardError, {})
		end
		return React.createElement(GameCardGroupable, {
			isLoading = true,
			gameName = "",
			gameThumbnail = "",
		})
	end

	return React.createElement(
		GameCardContainer,
		Cryo.Dictionary.join(joined, { universeId = universeId })
	)
end

return memo(PlaceIdContainer)