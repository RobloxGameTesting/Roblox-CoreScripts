-- 19 of 20 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local LuauPolyfill = require(parent2.LuauPolyfill)
local console = LuauPolyfill.console
local Object = LuauPolyfill.Object
local NavigationActions = require(parent.NavigationActions)
local Events = require(parent.Events)
local NavigationContext = require(parent.views.NavigationContext)
local getNavigation = require(parent.getNavigation)

local invariant = assert

local pathUtils = require(parent.routers.pathUtils)

local urlToPathAndParams = pathUtils.urlToPathAndParams

local function isStateful(props): boolean -- 2 equivalent calls inferred from this helper
	return not props.navigation
end

local function validateProps(props)
	if props.persistenceKey then
		warn(
			"You passed persistenceKey prop to a navigator. The persistenceKey prop was replaced by a more flexible persistence mechanism, please see the navigation state persistence docs for more information. Passing the persistenceKey prop is a no-op."
		)
	end

	if isStateful(props) then -- inferred equivalent call
		return
	end

	local containerProps = Object.assign(table.clone(props), {
		navigation = Object.None,
		screenProps = Object.None,
		persistNavigationState = Object.None,
		loadNavigationState = Object.None,

		externalDispatchConnector = Object.None,
	})

	if next(containerProps) ~= nil then
		error(
			"This navigator has both navigation and container props, so it is "
				.. ("unclear if it should own its own state. Remove props: %q "):format(
					table.concat(Object.keys(containerProps), ", ")
				) .. "if the navigator should get its state from the navigation prop. If the "
				.. "navigator should maintain its own state, do not pass a navigation prop."
		)
	end

	local persistNavigationState = props.persistNavigationState
	local loadNavigationState = props.loadNavigationState
	invariant(
		persistNavigationState == nil and loadNavigationState == nil
			or type(persistNavigationState) == "function" and type(loadNavigationState) == "function",
		"both persistNavigationState and loadNavigationState must either be undefined, or be functions"
	)
end

local _statefulContainerCount = 0
local function _TESTING_ONLY_reset_container_count()
	_statefulContainerCount = 0
end

local function createAppContainer(AppComponent, linkingProtocol)
	invariant(
		type(AppComponent) == "table" and AppComponent.router ~= nil,
		"AppComponent must be a navigator or a stateful Roact component with a 'router' field"
	)

	local containerName = string.format("NavigationContainer(%s)", tostring(AppComponent))
	local NavigationContainer = React.Component:extend(containerName)

	NavigationContainer.router = AppComponent.router

	function NavigationContainer.getDerivedStateFromProps(props)
		validateProps(props)
		return nil
	end

	function NavigationContainer:init()
		validateProps(self.props)

		self._actionEventSubscribers = {}
		self._initialAction = NavigationActions.init()

		local initialNav
		local containerIsStateful = self:_isStateful()
		if containerIsStateful and not self.props.loadNavigationState then
			initialNav = AppComponent.router.getStateForAction(self._initialAction)
		end

		self.state = { nav = initialNav }
	end

	function NavigationContainer:_updateExternalDispatchConnector()
		if self._disconnectExternalDispatch then
			self._disconnectExternalDispatch()
			self._disconnectExternalDispatch = nil
		end

		local externalDispatchConnector = self.props.externalDispatchConnector
		if externalDispatchConnector ~= nil then
			self._disconnectExternalDispatch = externalDispatchConnector(function(...)
				if self._isMounted then
					return self:dispatch(...)
				end

				return false
			end)
		end
	end

	function NavigationContainer:_renderLoading()
		return self.props.renderLoading and self.props.renderLoading()
	end

	function NavigationContainer:_isStateful()
		return isStateful(self.props) -- inferred equivalent call
	end

	function NavigationContainer:_handleOpenURL(args)
		local url = args.url
		local enableURLHandling = self.props.enableURLHandling
		local uriPrefix = self.props.uriPrefix

		if enableURLHandling == false then
			return
		end
		local parsedUrl = urlToPathAndParams(url, uriPrefix)
		if parsedUrl then
			local path = parsedUrl.path
			local params = parsedUrl.params
			local action = AppComponent.router.getActionForPathAndParams(path, params)
			if action then
				self:dispatch(action)
			end
		end
	end

	function NavigationContainer:_onNavigationStateChange(prevNav, nav, action)
		local onNavigationStateChange = self.props.onNavigationStateChange
		if onNavigationStateChange == nil and self:_isStateful() and _G.REACT_NAV_LOGGING then
			console.group("Navigation Dispatch: ")
			console.log("Action: ", action)
			console.log("New State: ", nav)
			console.log("Last State: ", prevNav)
			console.groupEnd()
			return
		end

		if type(onNavigationStateChange) == "function" then
			onNavigationStateChange(prevNav, nav, action)
		end
	end

	function NavigationContainer:didUpdate(oldProps)
		if self._navState == self.state.nav then
			self._navState = nil
		end

		if self.props.externalDispatchConnector ~= oldProps.externalDispatchConnector then
			self:_updateExternalDispatchConnector()
		end
	end

	function NavigationContainer:didMount()
		self._isMounted = true

		self:_updateExternalDispatchConnector()

		if not self:_isStateful() then
			return
		end

		if _G.__DEV__ and not self.props.detached and _statefulContainerCount > 0 then
			console.warn(
				"You should only render one navigator explicitly in your app, and other navigators should be rendered by including them in that navigator. Full details at: https://reactnavigation.org/docs/4.x/common-mistakes#explicitly-rendering-more-than-one-navigator"
			)
		end

		_statefulContainerCount += 1

		if linkingProtocol then
			linkingProtocol:listenForLuaURLs(function(url)
				self:_handleOpenURL({ url = url })
			end, false)
		end

		local parsedUrl
		local userProvidedStartupState
		if self.props.enableURLHandling ~= false then
			local startupParams = self:getStartupParams()
			parsedUrl = startupParams.parsedUrl
			userProvidedStartupState = startupParams.userProvidedStartupState
		end

		local action = self._initialAction
		local startupState = self.state.nav or AppComponent.router.getStateForAction(action)

		if userProvidedStartupState then
			startupState = userProvidedStartupState
		end

		if parsedUrl then
			local path = parsedUrl.path
			local params = parsedUrl.params
			local urlAction = AppComponent.router.getActionForPathAndParams(path, params)
			if urlAction then
				action = urlAction
				startupState = AppComponent.router.getStateForAction(urlAction, startupState)
			end
		end

		local function dispatchAction()
			for subscriber in self._actionEventSubscribers do
				subscriber({
					type = Events.Action,
					action = action,
					state = self.state.nav,
					lastState = nil,
				})
			end
		end

		if startupState == self.state.nav then
			spawn(dispatchAction)
			return
		end

		self:setState({ nav = startupState }, dispatchAction)
	end

	function NavigationContainer:getStartupParams()
		local props = self.props
		local uriPrefix = props.uriPrefix
		local loadNavigationState = props.loadNavigationState
		local url
		local loadedNavState

		if linkingProtocol then
			pcall(function()
				url = linkingProtocol:getLastLuaURL()
			end)
		end
		if loadNavigationState then
			pcall(function()
				loadedNavState = loadNavigationState()
			end)
		end

		return {
			parsedUrl = url and urlToPathAndParams(url, uriPrefix),
			userProvidedStartupState = loadedNavState,
		}
	end

	function NavigationContainer:_persistNavigationState(nav)
		local persistNavigationState = self.props.persistNavigationState
		if persistNavigationState then
			local success, errorMessage = pcall(persistNavigationState, nav)

			if not success then
				warn(
					"Uncaught error while calling persistNavigationState()! "
						.. "You should handle exceptions thrown from persistNavigationState(), "
						.. "ignoring them may result in undefined behavior.\n" .. errorMessage
				)
			end
		end
	end

	function NavigationContainer:willUnmount()
		self._isMounted = false

		if linkingProtocol then
			linkingProtocol:stopListeningForLuaURLs()
		end

		if self._disconnectExternalDispatch then
			self._disconnectExternalDispatch()
			self._disconnectExternalDispatch = nil
		end

		if self:_isStateful() then
			_statefulContainerCount -= 1
		end
	end

	function NavigationContainer:dispatch(action)
		if self.props.navigation then
			return self.props.navigation.dispatch(action)
		end

		self._navState = self._navState or self.state.nav
		local lastNavState = self._navState
		invariant(lastNavState ~= nil, "should be set in constructor if stateful")

		local reducedState = AppComponent.router.getStateForAction(action, lastNavState)
		local navState = reducedState
		if reducedState == nil then
			navState = lastNavState
		end

		local function dispatchActionEvents()
			for subscriber in self._actionEventSubscribers do
				subscriber({
					type = Events.Action,
					action = action,
					state = navState,
					lastState = lastNavState,
				})
			end
		end

		if reducedState == nil then
			dispatchActionEvents()
			return true
		end

		if navState ~= lastNavState then
			self._navState = navState

			self:setState({ nav = navState }, function()
				self:_onNavigationStateChange(lastNavState, navState, action)
				task.defer(dispatchActionEvents)
				self:_persistNavigationState(navState)
			end)

			return true
		end

		dispatchActionEvents()
		return false
	end

	function NavigationContainer:_getScreenProps(propKey, defaultValue)
		if propKey == nil then
			return self.props.screenProps
		end

		local screenProps = self.props.screenProps
		if screenProps == nil or screenProps[propKey] == nil then
			return defaultValue
		end

		return screenProps[propKey]
	end

	function NavigationContainer:render()
		local navigation = self.props.navigation

		if self:_isStateful() then
			local navState = self.state.nav
			if not navState then
				return self:_renderLoading()
			end

			if not self._navigation or self._navigation.state ~= navState then
				self._navigation = getNavigation(
					AppComponent.router,
					navState,
					function(...)
						return self:dispatch(...)
					end,
					self._actionEventSubscribers,
					function(...)
						return self:_getScreenProps(...)
					end,
					function()
						return self._navigation
					end
				)
			end

			navigation = self._navigation
		end

		invariant(navigation ~= nil, "failed to get navigation")

		return React.createElement(NavigationContext.Provider, { value = navigation }, {
			AppComponent = React.createElement(
				AppComponent,
				Object.assign(table.clone(self.props), { navigation = navigation })
			),
		})
	end

	return NavigationContainer
end

return {
	createAppContainer = createAppContainer,
	_TESTING_ONLY_reset_container_count = _TESTING_ONLY_reset_container_count,
}