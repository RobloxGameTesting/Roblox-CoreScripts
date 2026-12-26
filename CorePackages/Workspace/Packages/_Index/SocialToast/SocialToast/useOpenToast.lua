local SocialToast = script:FindFirstAncestor("SocialToast")
local parent = SocialToast.Parent
local NavigationRodux = require(parent.NavigationRodux)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local AppPage = require(parent.RobloxAppEnums).AppPage
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

return function()
	local dispatch = useDispatch()

	return React.useCallback(function(toastContent)
		local v = {
			name = AppPage.SocialToast,
			extraProps = { toastContent = toastContent },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v, nil))
		end
	end, {})
end