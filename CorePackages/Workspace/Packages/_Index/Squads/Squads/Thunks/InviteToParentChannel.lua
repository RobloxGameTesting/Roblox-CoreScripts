local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local HttpService = game:GetService("HttpService")

local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType

return function(params)
	return function(p)
		return params.squadExternalContext.inviteToParentChannel(params.dispatch, params.parentChannel, params.userIds)
			:andThen(function(p)
				if params.onSuccessCallback then
					params.onSuccessCallback(p)
				end
			end)
			:catch(function(err)
				local success, result = pcall(function()
					return HttpService:JSONDecode(err.Body)
				end)

				params.squadExternalContext.setSquadPrompt(p, {
					hideCancelButton = true,
					promptType = if success and result and result.reason_code == "participant_chat_disabled"
						then SquadPromptType.ParticipantChatDisabled
						else SquadPromptType.Error,
				})

				if params.onErrorCallback then
					params.onErrorCallback()
				end
			end)
	end
end