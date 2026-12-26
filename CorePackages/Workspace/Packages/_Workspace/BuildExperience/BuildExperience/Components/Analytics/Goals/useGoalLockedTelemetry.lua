local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AnalyticsEventContext = require(BuildExperience.Analytics.AnalyticsEventContext)
local AnalyticsPageEvents = require(BuildExperience.Analytics.AnalyticsPageEvents)
local GoalLockedActionId = require(BuildExperience.Analytics.Goals.GoalLockedActionId)
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)

local function useGoalLockedTelemetry(p: number, p2: string, p3, p4)
	local ref = React.useRef({})

	local analyticsEvent =
		if FFlagBuildExperienceEventContextTelemetry then React.useContext(AnalyticsEventContext) else nil

	React.useEffect(function()
		if p3 ~= nil then
			local text = `{p}.{p2}.{p3}.primary`
			if not ref.current[text] then
				ref.current[text] = true
				AnalyticsPageEvents.goalCtaImpression(p, p2, p3, "primary", analyticsEvent)
			end
		end

		if p4 ~= nil then
			local text = `{p}.{p2}.{p4}.secondary`
			if not ref.current[text] then
				ref.current[text] = true
				AnalyticsPageEvents.goalCtaImpression(p, p2, p4, "secondary", analyticsEvent)
			end
		end
	end, { p, p2, p3, p4, analyticsEvent })

	return React.useCallback(function(a, b)
		AnalyticsPageEvents.goalCtaClick(p, p2, b, a, analyticsEvent)
	end, { p, p2, analyticsEvent })
end

return useGoalLockedTelemetry