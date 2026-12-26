local ended = game:GetEngineFeature("VoiceChatSupported") and Enum.VoiceChatState.Ended or nil

local v = {
	voiceEnabled = false,
	voiceState = ended,
}

local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local React = require(CorePackages.Packages.React)
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local context = React.createContext(v)

local function provider(p)
	local state, setState = React.useState(v)

	local function updateVoiceState(_, newState) -- 2 equivalent calls inferred from this helper
		if newState ~= state.voiceState then
			setState({
				voiceEnabled = newState ~= Enum.VoiceChatState.Ended,

				voiceState = newState,
			})
		end
	end

	React.useEffect(function()
		local flag = true
		local stateChangedConnection
		if game:GetEngineFeature("VoiceChatSupported") then
			default:asyncInit()
				:andThen(function()
					if flag then
						default:SetupParticipantListeners()
						local service = default:getService()
						if service then
							updateVoiceState(nil, service.VoiceChatState) -- inferred equivalent call
							stateChangedConnection = service.StateChanged:Connect(updateVoiceState)
						end
					end
				end)
				:catch(function()
					updateVoiceState(nil, ended) -- inferred equivalent call
				end)
		end

		return function()
			flag = false
			if stateChangedConnection then
				stateChangedConnection:Disconnect()
				stateChangedConnection = nil
			end
		end
	end, {})

	return React.createElement(context.Provider, { value = state }, p.children)
end

return {
	Provider = provider,
	Consumer = context.Consumer,
	Context = context,
	withVoiceState = function(render)
		return React.createElement(context.Consumer, { render = render })
	end,
}