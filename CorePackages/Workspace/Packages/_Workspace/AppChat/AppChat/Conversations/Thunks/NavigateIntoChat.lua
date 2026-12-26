local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local NavigateIntoChat = require(AppChat.Actions.NavigateIntoChat)
local navigateToRoute = require(parent.NavigationRodux).Thunks.NavigateToRoute
local AppPage = require(parent.RobloxAppEnums).AppPage
local getFFlagEnableStandaloneAppChat = require(AppChat.Flags.getFFlagEnableStandaloneAppChat)
local EnumScreens = require(AppChat.EnumScreens)
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local list = {
	{ name = AppPage.Chat },
}

return function(params, flag: boolean)
	return function(object)
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.to(navigationCommands.fromLegacyPage(list[#list]), flag)
		else
			object:dispatch(navigateToRoute(list, flag))
		end
		object:dispatch(NavigateIntoChat({
			screen = if getFFlagEnableStandaloneAppChat() then EnumScreens.ChatConversation else EnumScreens.RoactChat,
			params = params,
		}))
	end
end