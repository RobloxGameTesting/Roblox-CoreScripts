local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local useStepRows = require(script.Parent.useStepRows)

local useStepRows2 = useStepRows.useStepRows

local function useTurnNamedStepViewModel(p)
	local segmentKey = p.segment.key
	local onNamedStep = p.onNamedStep
	local stepRows = useStepRows2(p.segment)
	local namedStep = useStepRows.getNamedStep(segmentKey, stepRows)
	local key = if namedStep ~= nil then namedStep.key else nil
	local title = if namedStep ~= nil then namedStep.title else nil
	local isRunning = if namedStep ~= nil then namedStep.isRunning else nil
	local isFailed = if namedStep ~= nil then namedStep.isFailed else nil
	React.useLayoutEffect(function()
		if key ~= nil and title ~= nil and isRunning ~= nil then
			onNamedStep(segmentKey, {
				segmentKey = segmentKey,
				key = key,
				title = title,
				isRunning = isRunning,
				isFailed = isFailed,
			})
		end
		return function()
			onNamedStep(segmentKey, nil)
		end
	end, { onNamedStep, segmentKey, key, title, isRunning, isFailed })
end

return useTurnNamedStepViewModel