local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local detail = game:DefineFastString("UnfilteredThreadsLearnMoreUrl", "https://en.help.roblox.com/")

return function()
	return function(object)
		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
			extraProps = { title = "" },
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			object:dispatch(navigateDown(v, nil))
		end
	end
end