local DiscoveryRouting = script:FindFirstAncestor("DiscoveryRouting")
local parent = DiscoveryRouting.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

return function(songId: string)
	return function(object)
		local v = {
			name = AppPage.SongDetail,
			songId = songId,
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			object:dispatch(navigateDown(v))
		end
	end
end