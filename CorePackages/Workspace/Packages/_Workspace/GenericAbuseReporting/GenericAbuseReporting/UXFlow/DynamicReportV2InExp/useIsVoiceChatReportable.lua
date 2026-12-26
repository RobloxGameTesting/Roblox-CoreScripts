local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local VoiceChatCore = require(parent.VoiceChatCore)
local VOICE_JOIN_PROGRESS = VoiceChatCore.Constants.VOICE_JOIN_PROGRESS

local function useIsVoiceChatReportable(object)
	local function computeIsVoiceChatReportable() -- 1 equivalent call inferred from this helper
		return object:UserVoiceEnabled() and object:GetVoiceJoinProgress() ~= VOICE_JOIN_PROGRESS.Suspended
	end

	local state, setState = React.useState(computeIsVoiceChatReportable)

	React.useEffect(function()
		local flag = true
		local function recheck()
			if not flag then
				return
			end
			setState(computeIsVoiceChatReportable()) -- inferred equivalent call
		end

		object:asyncInit():andThen(recheck):catch(recheck)

		local eventConnection = object.VoiceJoinProgressChanged.Event:Connect(recheck)

		return function()
			flag = false
			eventConnection:Disconnect()
		end
	end, { object })

	return state
end

return { useIsVoiceChatReportable = useIsVoiceChatReportable }