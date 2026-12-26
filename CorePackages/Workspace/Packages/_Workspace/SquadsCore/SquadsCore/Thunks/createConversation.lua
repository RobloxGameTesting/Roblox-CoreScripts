local SquadsCore = script:FindFirstAncestor("SquadsCore")

local HttpService = game:GetService("HttpService")

local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)

return function(params)
	return function(object)
		object:dispatch(params.squadContext.createConversation(
			params.conversationType,
			params.userIds,
			nil,
			params.source
		))
			:andThen(function(p)
				if params.onSuccessCallback then
					params.onSuccessCallback(p.id)
				end
			end)
			:catch(function(err)
				local success, result = pcall(function()
					return HttpService:JSONDecode(err.Body)
				end)

				params.squadContext.setSquadPrompt(object, {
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