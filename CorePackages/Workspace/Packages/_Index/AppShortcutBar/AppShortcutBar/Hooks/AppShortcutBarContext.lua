local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local GetButtonHoldStore = require(AppShortcutBar.Stores.GetButtonHoldStore)
local buttonHoldStore = GetButtonHoldStore(false)

local appShortcutBarStateActionEnum = {
	ButtonHoldStarted = "ButtonHoldStarted",
	ButtonHoldEnded = "ButtonHoldEnded",
}

local functions = {
	[appShortcutBarStateActionEnum.ButtonHoldStarted] = function(p, p2)
		local clone = table.clone(p)
		clone.heldProgress[p2.eventName] = p2.progress
		return clone
	end,
	[appShortcutBarStateActionEnum.ButtonHoldEnded] = function(p, p2)
		local clone = table.clone(p)
		clone.heldProgress[p2.eventName] = nil
		return clone
	end,
}

local function registryReducer(p, registry)
	local fn = functions[registry.type]
	if fn then
		return fn(p, registry.payload)
	end
	error("Unknown action: " .. registry.type)
end

local context = React.createContext(nil)
local function AppShortcutBarStateProvider(props)
	local state, dispatch = React.useReducer(registryReducer, { heldProgress = {} })
	return React.createElement(context.Provider, {
		value = { state = state, dispatch = dispatch },
	}, props.children)
end

return {
	Context = context,
	Provider = AppShortcutBarStateProvider,
	useDispatchButtonHoldStarted = buttonHoldStore.useDispatchButtonHoldStarted,
	useDispatchButtonHoldEnded = buttonHoldStore.useDispatchButtonHoldEnded,
	useHeldProgressByEvent = buttonHoldStore.useHeldProgressByEvent,
	AppShortcutBarStateActionEnum = appShortcutBarStateActionEnum,
}