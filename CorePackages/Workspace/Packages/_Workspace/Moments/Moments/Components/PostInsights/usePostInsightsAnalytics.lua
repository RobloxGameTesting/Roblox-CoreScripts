local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local getPostInsightsQueryParams = require(script.Parent.getPostInsightsQueryParams)
local metricSeriesToChartPoints = require(script.Parent.metricSeriesToChartPoints)

local DataStatus = CreatorAnalytics.DataStatus
local getCreatorAnalyticsStore = CreatorAnalytics.getCreatorAnalyticsStore

local v = {
	views = "lifetime_views",
	watchTime = "lifetime_watch_time",
	watchTimeNoReplay = "lifetime_watch_time_no_replay",
	joins = "lifetime_joins",
}

local function seriesTotal(p) -- 1 equivalent call inferred from this helper
	if p == nil then
		return nil
	end
	local sum = 0
	for _, dataPoint in p.dataPoints do
		sum += dataPoint.value
	end
	return sum
end

local function combineStatus(statuses)
	local ready = DataStatus.Ready
	for _, status in statuses do
		if status == DataStatus.Failed then
			return DataStatus.Failed
		elseif status == DataStatus.NotReady then
			ready = DataStatus.NotReady
		end
	end
	return ready
end

local function usePostInsightsAnalytics(p, p2: number?, value: number?)
	local postInsightsQueryParams = React.useMemo(function()
		return getPostInsightsQueryParams(p, p2 or os.time())
	end, { p.momentId, p.createdAt or false, p2 or false })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if postInsightsQueryParams == nil then
				return {
					params = postInsightsQueryParams,
					viewsStatus = DataStatus.Failed,
					views = nil,
					lifetimeStatus = DataStatus.Failed,
					lifetime = {},
					lifetimeStatuses = {},
				}
			end
			local creatorAnalyticsStore = getCreatorAnalyticsStore(p)
			local fetchResourceMetric = creatorAnalyticsStore.getAndFetchResourceMetric(postInsightsQueryParams.views)
			local lifetime = {}
			local lifetimeStatuses = {}
			local statuses = {}
			for k, v in postInsightsQueryParams.lifetime do
				local fetchResourceMetric2 = creatorAnalyticsStore.getAndFetchResourceMetric(v)
				lifetime[k] = fetchResourceMetric2.data(p)
				lifetimeStatuses[k] = fetchResourceMetric2.status(p)
				table.insert(statuses, fetchResourceMetric2.status(p))
			end
			return {
				params = postInsightsQueryParams,
				viewsStatus = fetchResourceMetric.status(p),
				views = fetchResourceMetric.data(p),
				lifetimeStatus = combineStatus(statuses),
				lifetime = lifetime,
				lifetimeStatuses = lifetimeStatuses,
			}
		end)
	end, { postInsightsQueryParams })
	local views = SignalsReact.useSignalState(computed)

	local ref = React.useRef({
		params = postInsightsQueryParams,
		views = nil,
		lifetimeTotals = {},

		lifetimeFailed = {},
	})
	local current = ref.current
	if current.params ~= postInsightsQueryParams then
		current.params = postInsightsQueryParams
		current.views = nil
		current.lifetimeTotals = {}
		current.lifetimeFailed = {}
	end
	if views.params == postInsightsQueryParams then
		if views.viewsStatus == DataStatus.Ready then
			current.views = views
		end
		for k, lifetimeStatus in views.lifetimeStatuses do
			if lifetimeStatus == DataStatus.Ready then
				current.lifetimeTotals[k] = seriesTotal(views.lifetime[k]) -- inferred equivalent call
			elseif lifetimeStatus == DataStatus.Failed then
				current.lifetimeFailed[k] = true
			end
		end
	end
	local views2 = if views.viewsStatus ~= DataStatus.Ready and current.views ~= nil then current.views else views
	local lifetimeTotals = current.lifetimeTotals

	local function lifetimeQueryStatus(key: string) -- 4 equivalent calls inferred from this helper
		if lifetimeTotals[key] ~= nil then
			return DataStatus.Ready
		elseif current.lifetimeFailed[key] then
			return DataStatus.Failed
		end
		return views.lifetimeStatuses[key] or DataStatus.Failed
	end
	local hasJoins = postInsightsQueryParams ~= nil
		and lifetimeTotals.views ~= nil
		and lifetimeTotals.watchTime ~= nil
		and lifetimeTotals.watchTimeNoReplay ~= nil
		and lifetimeTotals.joins ~= nil

	local duration = value or 600
	React.useEffect(function()
		if postInsightsQueryParams == nil then
			return
		end
		local thread
		local function scheduleRefresh() -- 1 equivalent call inferred from this helper
			thread = task.delay(duration, function()
				local creatorAnalyticsStore = getCreatorAnalyticsStore(false)
				creatorAnalyticsStore.refetchResourceMetric(postInsightsQueryParams.views)
				for _, v in postInsightsQueryParams.lifetime do
					creatorAnalyticsStore.refetchResourceMetric(v)
				end
				scheduleRefresh()
			end)
		end
		scheduleRefresh() -- inferred equivalent call
		return function()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { postInsightsQueryParams, duration })

	local viewsSeries = React.useMemo(function()
		if postInsightsQueryParams == nil or views2.viewsStatus ~= DataStatus.Ready then
			return nil
		end
		return metricSeriesToChartPoints(views2.views, postInsightsQueryParams.window)
	end, { postInsightsQueryParams, views2.viewsStatus, views2.views })

	local ref2 = React.useRef({
		params = nil,
		queries = {},

		inFlight = {},
	})
	React.useEffect(function()
		if postInsightsQueryParams == nil then
			return
		end
		local current = ref2.current
		if current.params ~= postInsightsQueryParams then
			current.params = postInsightsQueryParams
			current.queries = {}
			current.inFlight = {}
		end
		local function reportOnce(key: string, status)
			if current.queries[key] then
				return
			end
			if status == DataStatus.NotReady then
				if current.inFlight[key] == nil then
					current.inFlight[key] = os.clock()
				end
				return
			end
			local entry = current.inFlight[key]
			if entry == nil then
				return
			end
			local text = status == DataStatus.Ready and "success" or status == DataStatus.Failed and "failed" or nil

			if text == nil then
				return
			end
			current.queries[key] = true
			MomentsCommon.Analytics.reportMomentsPostInsightsRequest(key, text)
			local rounded = math.round((os.clock() - entry) * 1000)
			MomentsCommon.Analytics.reportMomentsPostInsightsRequestLatency(key, text, rounded)
		end
		reportOnce("views", views.viewsStatus)
		for k, v2 in v do
			reportOnce(v2, views.lifetimeStatuses[k])
		end
	end, { postInsightsQueryParams, views })

	return {
		viewsStatus = views2.viewsStatus,
		viewsSeries = viewsSeries,
		window = if postInsightsQueryParams ~= nil then postInsightsQueryParams.window else nil,
		lifetimeStatus = if hasJoins then DataStatus.Ready else views.lifetimeStatus,
		lifetimeViews = lifetimeTotals.views,
		lifetimeViewsStatus = lifetimeQueryStatus("views"), -- inferred equivalent call
		lifetimeWatchTimeSeconds = lifetimeTotals.watchTime,
		lifetimeWatchTimeStatus = lifetimeQueryStatus("watchTime"), -- inferred equivalent call
		lifetimeWatchTimeNoReplaySeconds = lifetimeTotals.watchTimeNoReplay,
		lifetimeWatchTimeNoReplayStatus = lifetimeQueryStatus("watchTimeNoReplay"), -- inferred equivalent call
		lifetimeJoins = lifetimeTotals.joins,
		lifetimeJoinsStatus = lifetimeQueryStatus("joins"), -- inferred equivalent call
	}
end

return usePostInsightsAnalytics