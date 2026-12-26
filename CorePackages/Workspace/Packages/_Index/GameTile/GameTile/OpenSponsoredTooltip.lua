local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local RobloxAppEnums = require(parent.RobloxAppEnums)
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local AppPage = RobloxAppEnums.AppPage
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local Responsive = require(parent.Responsive)
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

return function(p)
	return function(object)
		local isTouch = p == Responsive.Input.Touch

		if isTouch then
			local v = { name = AppPage.SponsoredTooltipPeekView }
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				object:dispatch(navigateDown(v))
			end
		else
			object:dispatch(setCentralOverlay(CentralOverlayType.SponsoredTooltip))
		end
	end
end