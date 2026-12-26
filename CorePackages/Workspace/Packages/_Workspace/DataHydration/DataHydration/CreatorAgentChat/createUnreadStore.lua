local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local FFlagBuildExperienceSuggestedContentRating = require(parent.SharedFlags).FFlagBuildExperienceSuggestedContentRating
local FFlagBuildExperienceUnreadDotPolish = require(parent.SharedFlags).FFlagBuildExperienceUnreadDotPolish
local FFlagBuildExperienceUnreadMetrics = require(parent.SharedFlags).FFlagBuildExperienceUnreadMetrics
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local onTerminal = require(script.Parent.onTerminal)
local unreadGameDots = require(script.Parent.unreadGameDots)
local types = require(script.Parent.types)

local classifyRequestFailure =
	if FFlagBuildExperienceUnreadMetrics then require(script.Parent.classifyRequestFailure) else nil

local function unreadStoreTelemetry() -- 3 equivalent calls inferred from this helper
	return require(script.Parent.unreadStoreTelemetry)
end

local function createUnreadStore(data)
	local sources = if FFlagBuildExperienceUnreadMetrics then {} else nil

	local v = if FFlagBuildExperienceUnreadMetrics then {} else nil

	local v2 = if FFlagBuildExperienceUnreadMetrics then {} else nil

	local getAccountGeneration
	local lastAccountGeneration

	local function setSource(key: string, value) -- 4 equivalent calls inferred from this helper
		v2[key] = (v2[key] or 0) + 1
		local source = sources[key]
		if source == nil or source == "Other" and value ~= nil then
			sources[key] = value or "Other"
		end
	end

	local function reported(callback, callback2) -- 2 equivalent calls inferred from this helper
		if not FFlagBuildExperienceUnreadMetrics then
			return callback
		end
		return function(request: string)
			local accountGeneration = if getAccountGeneration ~= nil then getAccountGeneration(false) else nil
			if accountGeneration ~= lastAccountGeneration then
				lastAccountGeneration = accountGeneration
				table.clear(v)
			end
			local source = sources[request] or v[request] and "Read" or "First"
			sources[request] = nil
			v[request] = true
			local v3 = v2[request] or 0
			local startTime = os.clock()
			local function report(p, failure)
				if
					(v2[request] or 0) ~= v3
					or getAccountGeneration ~= nil and getAccountGeneration(false) ~= accountGeneration
				then
					return
				end
				local summary, count
				if p ~= nil then
					summary, count = callback2(p)
				end
				unreadStoreTelemetry().reportRefresh({ -- inferred equivalent call
					request = request,
					source = source,
					durationMs = (os.clock() - startTime) * 1000,
					summary = summary,
					count = count,
					failure = failure,
				})
			end
			return callback(request):andThen(function(p)
				report(p, nil)
				return p
			end, function(err)
				local err2 = if typeof(err) == "table" then err else {}
				report(
					nil,
					classifyRequestFailure({
						status = "failed",
						errorCode = err2.responseCode,
						error = err2.errorMessage,
						response = err2.response,
					})
				)
				return Promise.reject(err)
			end)
		end
	end

	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = reported(function() -- inferred equivalent call
			return HttpClient.asPromise(data.unreadSummary())
		end, function(p)
			return p, nil
		end),
	})
	if FFlagBuildExperienceUnreadMetrics then
		getAccountGeneration = dataResolver.getAccountGeneration
	end

	local dataResolver2 = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = reported(function(kind: string) -- inferred equivalent call
			local entries = {}
			local nextCursorSet = {}
			local function page(cursor: string?)
				return HttpClient.asPromise(data.unreadList({
					kind = kind,
					cursor = cursor,
					limit = 100,
				})):andThen(function(p)
					for _, entry in p.entries do
						table.insert(entries, entry)
					end
					local nextCursor = p.nextCursor
					if nextCursor == nil then
						return { entries = entries }
					end
					if nextCursorSet[nextCursor] then
						return Promise.reject("Unread list returned a repeated cursor")
					end
					nextCursorSet[nextCursor] = true
					return page(nextCursor)
				end)
			end
			return page(nil)
		end, function(p)
			return nil, #p.entries
		end),
	})

	local function isListed(kind, universeId: string): boolean -- 1 equivalent call inferred from this helper
		local data = dataResolver2.getCachedItem(kind).data(false)
		if data == nil then
			return false
		end
		for _, entry in data.entries do
			if entry.universeId == universeId then
				return true
			end
		end
		return false
	end

	local function acknowledge(data2)
		local listed = isListed(data2.kind, data2.universeId) -- inferred equivalent call

		local event = if FFlagBuildExperienceUnreadMetrics then data2.event else nil

		local trigger =
			if FFlagBuildExperienceUnreadMetrics and FFlagBuildExperienceUnreadDotPolish then data2.trigger else nil

		if data2.event ~= nil then
			local data3 = dataResolver.getCachedItem("summary").data(false)

			if
				not (
					FFlagBuildExperienceSuggestedContentRating
					and (data3 == nil or unreadGameDots.hasReasons(data3))
				)
			then
				data2 = { kind = data2.kind, universeId = data2.universeId }
			end
		end
		local unreadAck = data.unreadAck(data2)
		onTerminal(
			unreadAck.state,
			function(p)
				if p.cleared or FFlagBuildExperienceSuggestedContentRating and p.stillUnread == true or listed then
					if FFlagBuildExperienceUnreadMetrics then
						setSource(data2.kind, "Ack") -- inferred equivalent call
						setSource("summary", "Ack") -- inferred equivalent call
					end
					dataResolver2.refetchItem(data2.kind)
					dataResolver.refetchItem("summary")
				end

				if FFlagBuildExperienceUnreadMetrics and (p.cleared or p.stillUnread == true) then
					unreadStoreTelemetry().reportAck({ -- inferred equivalent call
						kind = data2.kind,
						universeId = data2.universeId,
						event = event,
						trigger = trigger,
						result = p.stillUnread == true and "StillUnread" or "Cleared",
					})
				end
			end,
			if FFlagBuildExperienceUnreadMetrics then function()
				unreadStoreTelemetry().reportAck({ -- inferred equivalent call
					kind = data2.kind,
					universeId = data2.universeId,
					event = event,
					trigger = trigger,
					result = "Failed",
					failure = classifyRequestFailure(unreadAck.state(false)),
				})
			end else nil
		)

		return unreadAck
	end

	return {
		getSummary = function()
			return dataResolver.getCachedItem("summary")
		end,
		refreshSummary = function(value)
			if FFlagBuildExperienceUnreadMetrics then
				setSource("summary", value) -- inferred equivalent call
			end
			return dataResolver.refetchItem("summary")
		end,
		getAndFetchSummary = function()
			local fetchItem = dataResolver.getAndFetchItem("summary")
			return fetchItem
		end,
		getAccountGeneration = dataResolver.getAccountGeneration,
		getCategory = function(p)
			return dataResolver2.getCachedItem(p)
		end,
		refreshCategory = function(p, value)
			if FFlagBuildExperienceUnreadMetrics then
				setSource(p, value) -- inferred equivalent call
			end
			return dataResolver2.refetchItem(p)
		end,
		acknowledge = acknowledge,
		dispose = function()
			dataResolver.dispose()
			dataResolver2.dispose()
		end,
	}
end

return createUnreadStore