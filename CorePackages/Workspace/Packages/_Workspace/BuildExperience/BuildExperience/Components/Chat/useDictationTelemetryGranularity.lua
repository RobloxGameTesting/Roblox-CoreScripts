local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)

local function useDictationTelemetryGranularity(universeId: number?, placeId: number?, conversationId: string?)
	local ref = React.useRef({})
	ref.current = {
		universeId = universeId,
		placeId = placeId,
		conversationId = conversationId,
	}
	return React.useCallback(function()
		return ref.current
	end, {})
end

return useDictationTelemetryGranularity