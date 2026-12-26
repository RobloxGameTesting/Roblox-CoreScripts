local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local ChatLandingTelemetryEvents = require(AppChat.Components.ChatLanding.ChatLandingTelemetryEvents)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatSearchResultType = require(AppChat.Analytics.Enums.ChatSearchResultType)
local useConversationSearch = require(AppChat.Hooks.useConversationSearch)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local function useChatSearchResultsTelemetry(data, p: number?)
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local ref = React.useRef(telemetry.emit)
	ref.current = telemetry.emit
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef({ query = "", startedAt = 0 })
	local ref4 = React.useRef({ query = "", startedAt = 0 })

	local debouncedQuery = data.debouncedQuery

	if ref4.current.query ~= debouncedQuery then
		ref3.current = { query = debouncedQuery, startedAt = if debouncedQuery == "" then 0 else os.clock() }
	end

	React.useLayoutEffect(function()
		ref4.current = ref3.current
	end, { debouncedQuery })

	local searchResultCount = if p ~= nil then p else #data.items
	local hasError = data.hasError

	local v = debouncedQuery ~= "" and data.isActive and not data.isAwaitingResults

	React.useEffect(function()
		if not v then
			if debouncedQuery == "" then
				ref2.current = nil
			end
			return
		end
		if ref2.current == debouncedQuery then
			return
		end
		ref2.current = debouncedQuery

		ref.current(ChatLandingTelemetryEvents.SearchResultsRendered, {
			searchResultCount = searchResultCount,
			searchResultType = if hasError then ChatSearchResultType.Error
				elseif searchResultCount == 0 then ChatSearchResultType.NoResults
				else ChatSearchResultType.Results,

			searchLatencyMs = math.round((os.clock() - ref4.current.startedAt) * 1000),
		})
	end, { v, debouncedQuery, searchResultCount, hasError })
end

return useChatSearchResultsTelemetry