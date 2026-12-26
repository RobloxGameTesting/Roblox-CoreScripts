-- 13 of 14 functions are the same as in ReactRoblox 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local CollectionService = game:GetService("CollectionService")
local Package = script.Parent.Parent.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object
local inspect = LuauPolyfill.util.inspect

local __DEV__ = ReactGlobals.__DEV__

local console = require(Package.Shared).console

local React = require(Package.React)
local ReactSymbols = require(Package.Shared).ReactSymbols
local SingleEventManager = require(script.Parent.SingleEventManager)

local Type = require(Package.Shared).Type
local getDefaultInstanceProperty = require(script.Parent.getDefaultInstanceProperty)
local ReactRobloxHostTypesroblox = require(script.Parent.Parent["ReactRobloxHostTypes.roblox"])

local Tag = require(Package.React).Tag

local instanceToEventManager = {}
local instanceToBindings = {}

local function identity(...)
	return ...
end

local function setRobloxInstanceProperty(hostInstance, key, newValue) -- 1 equivalent call inferred from this helper
	if newValue == nil then
		local success = pcall(hostInstance.ResetPropertyToDefault, hostInstance, key)
		if success then
			return
		end

		local hostClass = hostInstance.ClassName
		local _, defaultValue = getDefaultInstanceProperty(hostClass, key)
		newValue = defaultValue
	end

	hostInstance[key] = newValue
end

local function removeBinding(hostInstance, key) -- 1 equivalent call inferred from this helper
	local bindings = instanceToBindings[hostInstance]
	if bindings ~= nil then
		local disconnect = bindings[key]
		disconnect()
		bindings[key] = nil
	end
end

local function attachBinding(hostInstance, key, newBinding)
	local function updateBoundProperty(newValue)
		local success, errorMessage = xpcall(setRobloxInstanceProperty, identity, hostInstance, key, newValue)

		if not success then
			local source = newBinding._source or "<enable DEV mode for stack>"
			local fullMessage = string.format(
				"Error updating binding or ref assigned to key %s of '%s' (%s).\n\nUpdated value:\n  %s\n\nError:\n  %s\n\n%s\n",
				key,
				hostInstance.Name,
				hostInstance.ClassName,
				tostring(newValue),
				errorMessage,
				source
			)
			console.error(fullMessage)

			error(fullMessage, 0)
		end
	end

	if instanceToBindings[hostInstance] == nil then
		instanceToBindings[hostInstance] = {}
	end

	instanceToBindings[hostInstance][key] = React.__subscribeToBinding(newBinding, updateBoundProperty)

	updateBoundProperty(newBinding:getValue())
end

local function applyTags(hostInstance, oldTags: string?, newTags: string?)
	if __DEV__ and newTags ~= nil and typeof(newTags) ~= "string" then
		console.error(
			"Type provided for ReactRoblox.Tag is invalid - tags should be specified as a single string, with individual tags delimited by spaces. Instead received:\n%s",
			inspect(newTags)
		)
		return
	end

	local oldTagSet = {}
	for str in string.gmatch(oldTags or "", "%S+") do
		oldTagSet[str] = true
	end
	local newTagSet = {}
	for str in string.gmatch(newTags or "", "%S+") do
		newTagSet[str] = true
	end

	for tag, _ in oldTagSet do
		if not newTagSet[tag] then
			CollectionService:RemoveTag(hostInstance, tag)
		end
	end
	for tag, _ in newTagSet do
		if not oldTagSet[tag] then
			CollectionService:AddTag(hostInstance, tag)
		end
	end
end

local function removeAllTags(hostInstance) -- 2 equivalent calls inferred from this helper
	for _, tag in CollectionService:GetTags(hostInstance) do
		CollectionService:RemoveTag(hostInstance, tag)
	end
end

local function applyProp(hostInstance, key, newValue, oldValue)
	local internalKeyType = Type.of(key)

	if internalKeyType == Type.HostEvent or internalKeyType == Type.HostChangeEvent then
		local eventManager = instanceToEventManager[hostInstance]
		if eventManager == nil then
			eventManager = SingleEventManager.new(hostInstance)
			instanceToEventManager[hostInstance] = eventManager
		end

		local eventName = key.name

		if internalKeyType == Type.HostChangeEvent then
			eventManager:connectPropertyChange(eventName, newValue)
		else
			eventManager:connectEvent(eventName, newValue)
		end

		return
	end

	local newIsBinding = typeof(newValue) == "table" and newValue["$$typeof"] == ReactSymbols.REACT_BINDING_TYPE
	local oldIsBinding = oldValue ~= nil
		and typeof(oldValue) == "table"
		and oldValue["$$typeof"] == ReactSymbols.REACT_BINDING_TYPE
	if oldIsBinding then
		removeBinding(hostInstance, key) -- inferred equivalent call
	end

	if newIsBinding then
		attachBinding(hostInstance, key, newValue)
	elseif key == Tag then
		applyTags(hostInstance, oldValue, newValue)
	else
		setRobloxInstanceProperty(hostInstance, key, newValue) -- inferred equivalent call
	end
end

local function applyProps(hostInstance, props)
	for propKey, value in props do
		if propKey ~= "ref" and propKey ~= "children" then
			applyProp(hostInstance, propKey, value)
		end
	end
end

local function setInitialProperties(domElement, _tag: string, rawProps, _rootContainerElement)
	local success, errorMessage = xpcall(applyProps, identity, domElement, rawProps)

	if not success then
		local fullMessage = string.format(
			"Error applying initial props to Roblox Instance '%s' (%s):\n  %s\n",
			domElement.Name,
			domElement.ClassName,
			tostring(errorMessage)
		)
		console.error(fullMessage)

		error(fullMessage, 0)
	end

	if instanceToEventManager[domElement] ~= nil then
		instanceToEventManager[domElement]:resume()
	end
end

local function safelyApplyProperties(domElement, updatePayload, lastProps)
	for i = 1, #updatePayload, 2 do
		local propKey = updatePayload[i]
		local value = updatePayload[i + 1]
		if value == Object.None then
			value = nil
		end

		if propKey ~= "ref" and propKey ~= "children" then
			applyProp(domElement, propKey, value, lastProps[propKey])
		end
	end
end

local function updateProperties(domElement, updatePayload, lastProps)
	if instanceToEventManager[domElement] ~= nil then
		instanceToEventManager[domElement]:suspend()
	end

	local success, errorMessage = xpcall(safelyApplyProperties, identity, domElement, updatePayload, lastProps)

	if not success then
		local fullMessage = string.format(
			"Error updating props on Roblox Instance '%s' (%s):\n  %s\n",
			domElement.Name,
			domElement.ClassName,
			errorMessage
		)
		console.error(fullMessage)

		error(fullMessage, 0)
	end

	if instanceToEventManager[domElement] ~= nil then
		instanceToEventManager[domElement]:resume()
	end
end

local _, FFlagReactFixBindingMemoryLeak = xpcall(function()
	return game:DefineFastFlag("ReactFixBindingMemoryLeak", false)
end, function()
	return true
end)

local function cleanupBindings(domElement) -- 2 equivalent calls inferred from this helper
	local instanceBindings = instanceToBindings[domElement]
	if instanceBindings ~= nil then
		for _, disconnectBinding in instanceBindings do
			disconnectBinding()
		end

		instanceToBindings[domElement] = nil
	end
end

local function cleanupHostComponent(domElement)
	if instanceToEventManager[domElement] ~= nil then
		instanceToEventManager[domElement] = nil
	end

	if FFlagReactFixBindingMemoryLeak then
		cleanupBindings(domElement) -- inferred equivalent call
	elseif instanceToBindings[domElement] ~= nil then
		instanceToBindings[domElement] = nil
	end

	if typeof(domElement) ~= "Instance" then
		return
	end
	removeAllTags(domElement) -- inferred equivalent call

	for _, descElement in domElement:GetDescendants() do
		if instanceToEventManager[descElement] ~= nil then
			instanceToEventManager[descElement] = nil
		end

		if FFlagReactFixBindingMemoryLeak then
			cleanupBindings(descElement) -- inferred equivalent call
		elseif instanceToBindings[descElement] ~= nil then
			instanceToBindings[descElement] = nil
		end
		removeAllTags(domElement) -- inferred equivalent call
	end
end

return {
	setInitialProperties = setInitialProperties,
	updateProperties = updateProperties,
	cleanupHostComponent = cleanupHostComponent,
	_instanceToEventManager = instanceToEventManager,
	_instanceToBindings = instanceToBindings,
}