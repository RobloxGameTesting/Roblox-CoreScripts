local NavigationCommands = require(script.NavigationCommands)
local AppNavigationRegistry = require(script.AppNavigationRegistry)

local parent = script.Parent
local FFlagEnableOnScreenAPIIntegration = require(parent.SharedFlags).FFlagEnableOnScreenAPIIntegration
local FFlagSignalsNavP3hMisc = require(parent.SharedFlags).FFlagSignalsNavP3hMisc

return {
	AppNavigationRegistry = AppNavigationRegistry,
	isNavigationAvailable = AppNavigationRegistry.isRegistered,
	NavigationCommands = NavigationCommands,
	useNavigationProps = require(script.useNavigationProps),
	withNavigationProps = require(script.withNavigationProps),
	withNavigationFocusIgnoringNavigation =
		if FFlagSignalsNavP3hMisc then require(script.withNavigationFocusIgnoringNavigation) else nil,

	CurrentTabContext = require(script.CurrentTabContext),
	TopBarContext = require(script.TopBarContext),
	resolveNavigationTarget = require(script.resolveNavigationTarget),
	useIsRouteOnScreen = if FFlagEnableOnScreenAPIIntegration then require(script.useIsRouteOnScreen) else nil,
	OnScreenContext = if FFlagEnableOnScreenAPIIntegration then require(script.OnScreenContext) else nil,
	useOnScreenNavigationListener =
		if FFlagEnableOnScreenAPIIntegration then require(script.useOnScreenNavigationListener) else nil,

	["jest.config"] = script["jest.config"],
}