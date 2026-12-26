local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local NavigateIntoChat = require(AppChat.Actions.NavigateIntoChat)
local Thunks = require(parent.NavigationRodux).Thunks
local AppPage = require(parent.RobloxAppEnums).AppPage
local EnumScreens = require(AppChat.EnumScreens)
local NetworkingSquads = require(parent.SquadsCore.Http).NetworkingSquads
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local FFlagEnableSquadDeeplinkWithChatId = require(parent.SharedFlags).FFlagEnableSquadDeeplinkWithChatId
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local list = {
	{ name = AppPage.Chat },
}

return function(p, flag: boolean)
	return function(object)
		local id = if FFlagEnableSquadDeeplinkWithChatId then p.conversationId else nil
		local partyId
		local state = object:getState()
		local deepValue2 = getDeepValue2(state, "Squad.Squad.currentSquad")
		local squadId = deepValue2 and deepValue2.squadId

		local fn = if FFlagEnableSquadDeeplinkWithChatId
			then function()
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.to(navigationCommands.fromLegacyPage(list[#list]), flag)
				else
					object:dispatch(Thunks.NavigateToRoute(list, flag))
				end
				if id and id ~= "" then
					if partyId and partyId ~= "" then
						object:dispatch(NavigateIntoChat({
							screen = EnumScreens.SquadLobby,
							params = {
								conversationId = id,
								squadId = if squadId and squadId ~= partyId then partyId else nil,
							},
						}))
					else
						object:dispatch(NavigateIntoChat({
							screen = EnumScreens.ChatConversation,
							params = { conversationId = id },
						}))
					end
				end
			end
			else nil

		if FFlagEnableSquadDeeplinkWithChatId then
			if p.partyId and p.partyId ~= "" then
				object:dispatch(NetworkingSquads.GetSquadFromSquadId.API({ squadId = p.partyId }))
					:andThen(function(p2)
						if getDeepValue2(p2, "responseBody.groupUp.parentChannelId") then
							partyId = p.partyId
							id = p2.responseBody.groupUp.parentChannelId
						end

						fn()
					end)
					:catch(function(_)
						fn()
					end)
			else
				fn()
			end
		else
			object:dispatch(NetworkingSquads.GetSquadFromSquadId.API({ squadId = p.partyId }))
				:andThen(function(p2)
					if getDeepValue2(p2, "responseBody.groupUp.parentChannelId") then
						local params = {
							conversationId = p2.responseBody.groupUp.parentChannelId,
							squadId = if squadId and squadId ~= p.partyId then p.partyId else nil,
						}

						if FFlagSignalsNavP3Dispatch then
							navigationCommands.to(navigationCommands.fromLegacyPage(list[#list]), flag)
						else
							object:dispatch(Thunks.NavigateToRoute(list, flag))
						end
						object:dispatch(NavigateIntoChat({
							screen = EnumScreens.SquadLobby,
							params = params,
						}))
					end
				end)
				:catch(function(_) end)
		end
	end
end