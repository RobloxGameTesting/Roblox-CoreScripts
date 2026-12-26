local parent = script.Parent
local parent2 = parent.Parent
local Types = require(parent.Types)
local startAmpUpsell = require(parent.startAmpUpsell)

return function(p, p2, flag: boolean?)
	return function(object)
		return startAmpUpsell(p, p2, function(extraProps): boolean
			local SharedFlags = require(parent2.SharedFlags)
			if not SharedFlags.FFlagEnableAmpV2Wizard then
				return false
			end
			local appPage = require(parent2.RobloxAppEnums).AppPage
			local v = { name = appPage.AmpV2Wizard, extraProps = extraProps }
			if SharedFlags.FFlagSignalsNavP3Dispatch or SharedFlags.FFlagSignalsNavP2NavigationPrimitives then
				local RobloxAppNavigation = require(parent2.RobloxAppNavigation)
				local appNavigationRegistry = RobloxAppNavigation.AppNavigationRegistry

				if
					not appNavigationRegistry.isRegistered()
					or not flag and appNavigationRegistry.get().getIsNavigating(false)
				then
					return false
				end
				local navigationCommands = RobloxAppNavigation.NavigationCommands
				navigationCommands.down(navigationCommands.fromLegacyPage(v), flag)
			else
				local navigation = object:getState().Navigation
				if not navigation or navigation.lockNavigationActions and not flag then
					return false
				end
				local NavigationRodux = require(parent2.NavigationRodux)
				object:dispatch(NavigationRodux.Thunks.NavigateDown(v, flag))
			end
			return true
		end, false)
	end
end