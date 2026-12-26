local Players = game:GetService("Players")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local Signals = require(parent.Signals)
local mutedError = require(parent.Loggers).mutedError

local getTrendingSearchQueries = require(AvatarExperienceSearch.Api.GetTrendingSearchQueries.getTrendingSearchQueries)
local getLocalUserId = require(AvatarExperienceSearch.Utils.getLocalUserId)
local FIntAXMaxTrendingSearchQueries = require(AvatarExperienceSearch.Flags.FIntAXMaxTrendingSearchQueries)

local function capQueries(list)
	if #list <= FIntAXMaxTrendingSearchQueries then
		return list
	end
	return table.move(list, 1, FIntAXMaxTrendingSearchQueries, 1, {})
end

local function createTrendingSearchQueriesStore()
	local signal, fn = Signals.createSignal({})

	local startTime
	local currentLocalUserId
	local debounce = false

	local function isCacheFresh(): boolean -- 1 equivalent call inferred from this helper
		return startTime ~= nil and os.clock() - startTime < 3600
	end

	local function fetchQueriesIfNeeded(p)
		local localUserId = getLocalUserId(Players)

		if startTime ~= nil and localUserId ~= currentLocalUserId then
			startTime = nil
			currentLocalUserId = nil
			fn({})
		end

		if debounce or isCacheFresh() then -- inferred equivalent call
			return function() end
		end
		debounce = true

		local flag = false
		local flag2 = false
		local trendingSearchQueries, fn2 = getTrendingSearchQueries(p)

		trendingSearchQueries:andThen(function(list)
			if flag then
				return
			end
			flag2 = true
			debounce = false
			startTime = os.clock()
			currentLocalUserId = localUserId
			fn(capQueries(list))
		end, function(err)
			if flag then
				return
			end
			flag2 = true
			debounce = false
			mutedError(`Failed to fetch trending search queries: {tostring(err)}`)
		end)

		return function()
			if flag or flag2 then
				return
			end
			flag = true
			debounce = false
			fn2()
		end
	end

	return {
		getQueries = signal,
		fetchQueriesIfNeeded = fetchQueriesIfNeeded,
	}
end

return createTrendingSearchQueriesStore