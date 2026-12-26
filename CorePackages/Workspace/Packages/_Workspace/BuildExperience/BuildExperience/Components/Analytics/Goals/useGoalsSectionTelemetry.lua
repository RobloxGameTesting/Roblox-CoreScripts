local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local AnalyticsEventContext = require(BuildExperience.Analytics.AnalyticsEventContext)
local AnalyticsPageEvents = require(BuildExperience.Analytics.AnalyticsPageEvents)
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)
local useGoalsSectionViewModel = require(script.Parent.useGoalsSectionViewModel)

local function useGoalsSectionTelemetry(p: number, p2, flag: boolean, items)
	local ref = React.useRef({})

	local analyticsEvent =
		if FFlagBuildExperienceEventContextTelemetry then React.useContext(AnalyticsEventContext) else nil

	React.useEffect(function()
		if not flag then
			return
		end

		for _, item in items do
			local text = item.isLocked and "locked" or "unlocked"
			local text2 = `{p}.{p2}.{item.goal.id}.{text}`
			if not ref.current[text2] then
				ref.current[text2] = true
				AnalyticsPageEvents.goalImpression(p, item.goal.id, text, p2, analyticsEvent)
			end
		end
	end, { flag, items, p, p2, analyticsEvent })
end

return useGoalsSectionTelemetry