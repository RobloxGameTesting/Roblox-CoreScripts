local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP2NavigationPrimitives = SharedFlags.FFlagSignalsNavP2NavigationPrimitives

local navigationCommands =
	if FFlagSignalsNavP2NavigationPrimitives then require(parent.RobloxAppNavigation).NavigationCommands else nil

local Cryo = require(parent.Cryo)
local SetNavigationLocked = require(NavigationRodux.Thunks.SetNavigationLocked)
local ArgCheck = require(parent.ArgCheck)

local RoactNavigation = require(parent.RoactNavigation)
local RNAdapterThunk = require(NavigationRodux.Thunks.RNAdapterThunk)

return function(p, p2)
	ArgCheck.isType(p, "table", "page")
	ArgCheck.isTypeOrNil(p2, "boolean", "bypassNavigationLock")

	if FFlagSignalsNavP2NavigationPrimitives then
		return function()
			navigationCommands.down(navigationCommands.fromLegacyPage(p), p2)
		end
	end

	return RNAdapterThunk.new("NavigateDown", function(object, callback)
		local lockNavigationActions = object:getState().Navigation.lockNavigationActions
		if lockNavigationActions and not p2 then
			return
		end

		object:dispatch(SetNavigationLocked(true))

		callback(RoactNavigation.StackActions.push({
			routeName = p.name,
			params = Cryo.Dictionary.join(p, {
				name = Cryo.None,
				rnKey = Cryo.None,
			}),
		}))
	end)
end