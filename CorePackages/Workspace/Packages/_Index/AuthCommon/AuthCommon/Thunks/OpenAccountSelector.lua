local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

return function(extraProps, flag, flag2)
	return function(object)
		if flag then
			if flag2 then
				object:dispatch(setCentralOverlay(CentralOverlayType.AccountSwitcher, extraProps))
			else
				local v = {
					name = AppPage.AccountSelectorPeekView,
					extraProps = extraProps,
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					object:dispatch(navigateDown(v))
				end
			end
		else
			object:dispatch(setCentralOverlay(CentralOverlayType.AccountSelector, extraProps))
		end
	end
end