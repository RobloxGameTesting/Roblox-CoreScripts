local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local TurnWorkTelemetryContext = require(BuildExperience.Chat.TurnWorkTelemetryContext)
local summarizeSteps = require(BuildExperience.Telemetry.summarizeSteps)
local useStepRows = require(script.Parent.useStepRows).useStepRows

local function useTurnStepCounterViewModel(p)
	local turnWorkTelemetry = React.useContext(TurnWorkTelemetryContext)
	local stepRows = useStepRows(p.segment)
	local summarizeSteps2 = React.useMemo(function()
		return summarizeSteps.summarizeSteps(stepRows)
	end, { stepRows })
	local key = p.segment.key
	React.useLayoutEffect(function()
		if turnWorkTelemetry ~= nil then
			turnWorkTelemetry.setSegmentSteps(key, summarizeSteps2)
		end
		return function()
			if turnWorkTelemetry ~= nil then
				turnWorkTelemetry.setSegmentSteps(key, nil)
			end
		end
	end, { turnWorkTelemetry, key, summarizeSteps2 })
end

return useTurnStepCounterViewModel