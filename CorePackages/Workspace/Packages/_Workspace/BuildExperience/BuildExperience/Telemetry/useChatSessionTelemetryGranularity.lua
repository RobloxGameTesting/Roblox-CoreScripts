local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local React = require(parent.React)

local sendBuildExperienceEvent = require(script.Parent.sendBuildExperienceEvent)

local function useChatSessionTelemetryGranularity(current)
	local ref = React.useRef(current)
	ref.current = current
	return React.useCallback(function()
		local current = ref.current
		if current == nil then
			return {}
		end
		return {
			universeId = current.universeId,
			placeId = current.placeId,
			conversationId = current.getCasSessionId(),
		}
	end, {})
end

return useChatSessionTelemetryGranularity