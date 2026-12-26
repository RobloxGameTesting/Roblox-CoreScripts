local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject

local functions = {
	registered = function(byName, p)
		local guiObjects = byName[p.name] or {}

		for _, guiObject in guiObjects do
			if guiObject == p.guiObject then
				return byName
			end
		end

		local clone = table.clone(byName)
		local clone2 = table.clone(guiObjects)
		table.insert(clone2, p.guiObject)
		clone[p.name] = clone2
		return clone
	end,
	deRegistered = function(guiObjects, p)
		local guiObjects2 = guiObjects[p.name]
		if not guiObjects2 or #guiObjects2 == 0 then
			return guiObjects
		end

		local guiObjects3 = {}
		for _, guiObject in guiObjects2 do
			if guiObject ~= p.guiObject then
				table.insert(guiObjects3, guiObject)
			end
		end

		local clone = table.clone(guiObjects)
		if #guiObjects3 == 0 then
			clone[p.name] = nil
		else
			clone[p.name] = guiObjects3
		end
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
local function FocusNavigableSurfaceRegistryProvider(props)
	local state, dispatch = React.useReducer(registryReducer, {})
	return React.createElement(context.Provider, {
		value = { state = state, dispatch = dispatch },
	}, props.children)
end

local function useRegistryEntry(key: string) -- 1 equivalent call inferred from this helper
	local context2 = React.useContext(context)
	if context2 == nil then
		return nil
	end

	local entry = context2.state[key]

	if entry == nil or #entry == 0 then
		return nil
	end

	return entry[#entry]
end

local function useRegistryEntries(key: string)
	local context2 = React.useContext(context)
	if context2 == nil then
		return nil
	end

	return context2.state[key]
end

local function useRegisterFocusNavigableSurface()
	local context2 = React.useContext(context)
	local dispatch = if context2 then context2.dispatch else nil
	return React.useCallback(function(name: string, guiObject)
		if dispatch then
			dispatch({
				type = "registered",
				payload = {
					name = name,
					guiObject = guiObject,
				},
			})
		end
	end, { dispatch })
end

local function useDeRegisterFocusNavigableSurface()
	local context2 = React.useContext(context)
	local dispatch = if context2 then context2.dispatch else nil
	return React.useCallback(function(name: string, guiObject)
		if dispatch then
			dispatch({
				type = "deRegistered",
				payload = {
					name = name,
					guiObject = guiObject,
				},
			})
		end
	end, { dispatch })
end

local function useFocusRegistryEntry(entry: string)
	local focusGuiObject = useFocusGuiObject()
	local registryEntry = useRegistryEntry(entry) -- inferred equivalent call
	return React.useCallback(function()
		if registryEntry then
			focusGuiObject(registryEntry)
		end
	end, { focusGuiObject, registryEntry })
end

return {
	Provider = FocusNavigableSurfaceRegistryProvider,
	registryContext = context,
	useRegisterFocusNavigableSurface = useRegisterFocusNavigableSurface,
	useDeRegisterFocusNavigableSurface = useDeRegisterFocusNavigableSurface,
	useRegistryEntry = useRegistryEntry,
	useRegistryEntries = useRegistryEntries,
	useFocusRegistryEntry = useFocusRegistryEntry,
}