local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)
local getDeepValue = require(AppChat.Utils.getDeepValue)
local multiGetConversationDetails = require(AppChat.Conversations.Thunks.multiGetConversationDetails)
local result = require(AppChat.Logger):new(script.Name)
local AppChatNetworking = require(parent.AppChatNetworking)
local refreshConversationUnfilteredThreadsDetails = require(script.Parent.refreshConversationUnfilteredThreadsDetails)

local FIntUnfilteredThreadsPvDelayMs = require(AppChat.Flags.FIntUnfilteredThreadsPvDelayMs)

return function(p: string?, flag: boolean?)
	return function(object)
		local state = object:getState()
		local deepValue = getDeepValue(state, "ChatAppReducer.Conversations") or {}
		local filteredMap = Cryo.List.filterMap(Cryo.Dictionary.values(deepValue), function(p)
			if p and p.id and p.source ~= "friends" then
				return p.id
			end

			return nil
		end)

		return Promise.delay(FIntUnfilteredThreadsPvDelayMs / 1000):andThen(function()
			if filteredMap then
				object:dispatch(multiGetConversationDetails(filteredMap)):catch(function(err)
					result:warning("Error in multiGetConversationDetails thunk. Error: {}", tostring(err))
				end)
			end
			object:dispatch(AppChatNetworking.rodux.GetChatLandingModal.API(flag)):catch(function(err)
				result:warning("Error in GetChatLandingModal request. Error: {}", tostring(err))
			end)

			if p then
				object:dispatch(refreshConversationUnfilteredThreadsDetails(p, flag))
			end
		end)
	end
end