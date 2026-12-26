local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local parseSessionStream = require(script.Parent.parseSessionStream)

local function useSessionSummary(p)
	local callback = React.useCallback(function(p2)
		return p.getMergedHistory(p2)
	end, { p })
	local signalState = SignalsReact.useSignalState(callback)
	return React.useMemo(function()
		local sessionStream = parseSessionStream(signalState, { sessionId = p.getCasSessionId() })
		return {
			subagentTaskState = sessionStream.subagentTaskState,
			hasPublishedTurn = sessionStream.includesPublishTool,
		}
	end, { signalState, p })
end

return useSessionSummary