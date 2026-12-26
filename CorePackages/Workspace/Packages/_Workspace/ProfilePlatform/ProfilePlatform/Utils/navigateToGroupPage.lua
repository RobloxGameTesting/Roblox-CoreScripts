local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local NavigationRodux = require(parent.NavigationRodux)
local RoactNavigation = require(parent.RoactNavigation)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP2NavigationPrimitives = SharedFlags.FFlagSignalsNavP2NavigationPrimitives

local navigationCommands =
	if FFlagSignalsNavP2NavigationPrimitives then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function homeAction()
	local tempRnSwitchNavigatorName = NavigationRodux.Constants.TempRnSwitchNavigatorName
	return RoactNavigation.Actions.navigate({
		routeName = tempRnSwitchNavigatorName,
		key = tempRnSwitchNavigatorName,
		action = RoactNavigation.Actions.navigate({ routeName = AppPage.Home, key = AppPage.Home }),
	})
end

local function navigateToGroupPage(p, callback)
	if FFlagSignalsNavP2NavigationPrimitives then
		navigationCommands.resetStack({
			{ routeName = AppPage.Home, key = AppPage.Home },
			navigationCommands.fromLegacyPage(p),
		}, {
			wrapAction = function(_, p)
				return if p.routeName == AppPage.Home then homeAction() else nil
			end,
		})
		return
	end

	callback(NavigationRodux.Thunks.RNAdapterThunk.new("NavigateToCommunityPage", function(object, callback)
		if object:getState().Navigation.lockNavigationActions then
			return
		end
		local params = { detail = p.detail, extraProps = p.extraProps }
		object:dispatch(NavigationRodux.Thunks.SetNavigationLocked(true))
		callback(RoactNavigation.StackActions.reset({
			index = 2,
			actions = {
				homeAction(),
				RoactNavigation.Actions.navigate({ routeName = AppPage.Groups, params = params }),
			},
		}))
	end))
end

return navigateToGroupPage