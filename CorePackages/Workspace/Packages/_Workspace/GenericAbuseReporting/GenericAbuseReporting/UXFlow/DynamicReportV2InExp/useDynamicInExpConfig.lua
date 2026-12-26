local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)

local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local fetchConfigWithAttributes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.fetchConfigWithAttributes)
local inExperienceConfig = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.inExperienceConfig)
local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local getNewRunId = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.reducer).getNewRunId
local sendAnalyticsEvent = analyticsService.sendAnalyticsEvent
local TelemetryEventType = analyticsService.TelemetryEventType

local InExperience = AbuseVector.InExperience

local function getCacheKey(inExperience: string, items): string
	local keys = {}
	for key in pairs(items) do
		table.insert(keys, key)
	end
	table.sort(keys)

	local texts = { inExperience }
	for _, key in ipairs(keys) do
		table.insert(texts, key .. "=" .. tostring(items[key]))
	end
	return table.concat(texts, ":")
end

local v

local function clearCacheForTesting()
	v = nil
end

local function useDynamicInExpConfig(flag: boolean, items)
	local roactService = useRoactService(RoactNetworking)
	local cacheKey = getCacheKey(InExperience, items)
	local state, setState = React.useState(nil)
	local hasError, setHasError = React.useState(false)
	local ref = React.useRef(0)

	local config = if state then state.data else nil

	if state and state.key ~= cacheKey then
		config = nil
	end

	React.useEffect(function()
		if not flag then
			setState(nil)
			return
		end

		local experienceTargetId = items.experienceTargetId
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		if v and v.key == cacheKey and unixTimestampMillis - v.fetchedAtMs <= 1_800_000 then
			setState({
				key = cacheKey,
				data = v.data,
			})
			setHasError(false)
			sendAnalyticsEvent({
				abuse_vector = InExperience,
				target_id = experienceTargetId,
				run_id = "unknown",
				total_duration = 0,
				path = {},
				config_name = v.data.name,
			}, {
				sub_event_type = TelemetryEventType.ConfigLoaded,
				config_load_detail = {
					load_duration_ms = 0,
					cache_hit = true,
					retry_count = 0,
				},
			})

			return
		end

		local current = ref.current + 1
		ref.current = current
		setState(nil)
		setHasError(false)

		local unixTimestampMillis2 = DateTime.now().UnixTimestampMillis
		fetchConfigWithAttributes(roactService, InExperience, items)
			:andThen(function(p)
				if ref.current ~= current then
					return
				end
				local responseBody = p.responseBody
				v = { key = cacheKey, data = responseBody, fetchedAtMs = DateTime.now().UnixTimestampMillis }
				setState({
					key = cacheKey,
					data = responseBody,
				})
				sendAnalyticsEvent({
					abuse_vector = InExperience,
					target_id = experienceTargetId,
					run_id = "unknown",
					total_duration = 0,
					path = {},
					config_name = responseBody.name,
				}, {
					sub_event_type = TelemetryEventType.ConfigLoaded,
					config_load_detail = {
						load_duration_ms = DateTime.now().UnixTimestampMillis - unixTimestampMillis2,
						cache_hit = false,
						retry_count = 0,
					},
				})
			end)
			:catch(function(err)
				if ref.current ~= current then
					return
				end
				warn("Failed to fetch Dynamic Report V2 config:", err)
				setHasError(true)
				sendAnalyticsEvent({
					abuse_vector = InExperience,
					target_id = experienceTargetId,
					run_id = getNewRunId(),
					total_duration = 0,
					path = {},
				}, {
					sub_event_type = TelemetryEventType.Error,
					error_detail = if FFlagAbuseReportImproveErrorEvents
						then formatErrorDetailForAnalytics("Failed to fetch config", err)
						else {
							error_message = "Failed to fetch config: "
								.. string.sub(Dash.pretty(err, { depth = 2 }), 1, 256),
						},
				})
			end)
	end, { roactService, flag, items, cacheKey })

	return {
		config = config,
		hasError = hasError,
		setHasError = setHasError,
		abuseVector = InExperience,
	}
end

return {
	useDynamicInExpConfig = useDynamicInExpConfig,
	clearCacheForTesting = clearCacheForTesting,
	CONFIG_CACHE_TTL_MS = 1_800_000,
}