local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local getCreatorAnalyticsStore = CreatorAnalytics.getCreatorAnalyticsStore

local function useMetricMetadata(current, value: number?)
	local text = table.concat(current, ",")

	local fetchMetricMetadata = getCreatorAnalyticsStore(false).getAndFetchMetricMetadata(current)
	local latestByMetric = SignalsReact.useSignalState(fetchMetricMetadata.data)
	local status = SignalsReact.useSignalState(fetchMetricMetadata.status)

	local ref = React.useRef(current)
	ref.current = current

	local duration = value or 600
	React.useEffect(function()
		local thread
		local function scheduleRefresh() -- 1 equivalent call inferred from this helper
			thread = task.delay(duration, function()
				getCreatorAnalyticsStore(false).getAndFetchMetricMetadata(ref.current)
				scheduleRefresh()
			end)
		end
		scheduleRefresh() -- inferred equivalent call
		return function()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { text, duration })

	return {
		latestByMetric = latestByMetric,
		status = status,
	}
end

return useMetricMetadata