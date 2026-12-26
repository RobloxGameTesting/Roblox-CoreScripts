-- 10 of 11 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object

local console = require(Package.Shared).console

local Shared = require(Package.Shared)
local enableAllocationTrims = Shared.ReactFeatureFlags.enableAllocationTrims

local ReactNoopUpdateQueue = require(script.Parent.ReactNoopUpdateQueue)
local emptyObject = {}

local __DEV__ = ReactGlobals.__DEV__
local __COMPAT_WARNINGS__ = ReactGlobals.__COMPAT_WARNINGS__

if __DEV__ then
	Object.freeze(emptyObject)
end

local UninitializedState = require(Package.Shared).UninitializedState

local v = { isReactComponent = true }

local function trimPath(path: string) -- 2 equivalent calls inferred from this helper
	local pascalFile = string.match(path, "%.%u[%.%w]-$")
	if pascalFile then
		return string.gsub(pascalFile, "^%.", "")
	end

	return path
end

local function warnAboutExistingLifecycle(componentName, newName, existingName)
	console.warn(
		"%s already defined '%s', but it also defining the deprecated Roact method '%s'. %s should only implement one of these methods, preferably using the non-deprecated name.",
		componentName,
		existingName,
		newName,
		componentName
	)
end

local function warnAboutDeprecatedLifecycleName(componentName, newName, existingName)
	if __DEV__ and __COMPAT_WARNINGS__ then
		local path, linenum = debug.info(3, "sln")
		console.warn(
			"%s is using method '%s', which is no longer supported and should be updated to '%s'\nFile: %s:%s",
			componentName,
			newName,
			existingName,
			trimPath(path), -- inferred equivalent call
			tostring(linenum)
		)
	end
end

local lifecycleNames = {
	didMount = "componentDidMount",
	shouldUpdate = "shouldComponentUpdate",
	willUpdate = "UNSAFE_componentWillUpdate",
	didUpdate = "componentDidUpdate",
	willUnmount = "componentWillUnmount",
}

local function handleNewLifecycle(self, key, value)
	if lifecycleNames[key] ~= nil then
		if self[lifecycleNames[key]] ~= nil then
			local componentName = self.__componentName
			local existingName = lifecycleNames[key]
			console.warn(
				"%s already defined '%s', but it also defining the deprecated Roact method '%s'. %s should only implement one of these methods, preferably using the non-deprecated name.",
				componentName,
				existingName,
				key,
				componentName
			)
		elseif key == "willUpdate" and self.componentWillUpdate then
			local componentName = self.__componentName
			console.warn(
				"%s already defined '%s', but it also defining the deprecated Roact method '%s'. %s should only implement one of these methods, preferably using the non-deprecated name.",
				componentName,
				"UNSAFE_componentWillUpdate",
				key,
				componentName
			)
		else
			local componentName = self.__componentName

			local existingName = lifecycleNames[key]

			if __DEV__ and __COMPAT_WARNINGS__ then
				local path, linenum = debug.info(3, "sln")
				console.warn(
					"%s is using method '%s', which is no longer supported and should be updated to '%s'\nFile: %s:%s",
					componentName,
					key,
					existingName,
					trimPath(path), -- inferred equivalent call
					tostring(linenum)
				)
			end
		end

		key = lifecycleNames[key]
	end
	rawset(self, key, value)
end

local class2 = {
	__newindex = handleNewLifecycle,
	__index = v,
	__tostring = function(self)
		return self.__componentName
	end,
}

local Component = setmetatable({ __componentName = "Component" }, class2)

local InstancePoolSize = if not ReactGlobals.__TESTEZ_RUNNING_TEST__ then 900 else 0
local InstancePoolIndex = 1
local InstancePool = table.create(InstancePoolSize)
for _ = 1, InstancePoolSize do
	table.insert(InstancePool, {
		props = nil,
		context = nil,

		state = UninitializedState,
		__refs = emptyObject,
		__updater = ReactNoopUpdateQueue,
	})
end

local function setStateInInit(componentInstance, statePayload, callback: nil)
	if __DEV__ and callback ~= nil then
		console.warn(
			'Received a `callback` argument to `setState` during initialization of "%s". The callback behavior is not supported when using `setState` in `init`.\n\nConsider defining similar behavior in a `compontentDidMount` method instead.',
			componentInstance.__componentName
		)
	end

	local typeStatePayload = statePayload and type(statePayload)
	if statePayload == nil or typeStatePayload ~= "table" and typeStatePayload ~= "function" then
		error(
			"setState(...): takes an object of state variables to update or a function which returns an object of state variables."
		)
	end

	local prevState = componentInstance.state

	local partialState
	if typeStatePayload == "function" then
		partialState = statePayload(prevState, componentInstance.props)
	else
		partialState = statePayload
	end

	if enableAllocationTrims then
		if type(prevState) == "table" and getmetatable(prevState) == nil then
			componentInstance.state = Object.assign(table.clone(prevState), partialState)
		else
			componentInstance.state = Object.assign({}, prevState, partialState)
		end
	else
		componentInstance.state = Object.assign({}, prevState, partialState)
	end
end

function Component:extend(name)
	if name == nil then
		if __COMPAT_WARNINGS__ then
			console.warn(
				"Component:extend() accepting no arguments is deprecated, and will not be supported in a future version of Roact. Please provide an explicit name."
			)
		end

		name = ""
	elseif type(name) ~= "string" then
		error("Component class name must be a string")
	end

	local class = {
		__componentName = name,
		setState = self.setState,
		forceUpdate = self.forceUpdate,
		init = nil,
	}

	class.__index = class

	function class.__ctor(props, context, updater)
		local instance

		if InstancePoolIndex <= InstancePoolSize then
			instance = InstancePool[InstancePoolIndex]

			instance.props = props
			instance.context = context

			InstancePool[InstancePoolIndex] = nil
			InstancePoolIndex += 1
		else
			instance = {
				props = props,
				context = context,
				state = UninitializedState,
				__refs = emptyObject,
				__updater = updater or ReactNoopUpdateQueue,
			}
		end

		instance = setmetatable(instance, class)

		if class.init and type(class.init) == "function" then
			instance.setState = setStateInInit

			class.init(instance, props, context)

			instance.setState = nil
		end

		return instance
	end

	setmetatable(class, getmetatable(self))

	return class
end

function Component:setState(partialState, callback)
	if partialState ~= nil and type(partialState) ~= "table" and type(partialState) ~= "function" then
		error(
			"setState(...): takes an object of state variables to update or a function which returns an object of state variables."
		)
	end

	self.__updater.enqueueSetState(self, partialState, callback, "setState")
end

function Component:forceUpdate(callback)
	self.__updater.enqueueForceUpdate(self, callback, "forceUpdate")
end

if __DEV__ then
	local dict = {
		isMounted = {
			"isMounted",
			"Instead, make sure to clean up subscriptions and pending requests in componentWillUnmount to prevent memory leaks.",
		},

		replaceState = {
			"replaceState",
			"Refactor your code to use setState instead (see https://github.com/facebook/react/issues/3236).",
		},
	}

	local function fn(key, info) -- 1 equivalent call inferred from this helper
		Component[key] = function()
			console.warn(
				"%s(...) is deprecated in plain JavaScript React classes. %s",
				info[1],
				info[2]
			)
			return nil
		end
	end

	for k, _ in dict do
		if dict[k] ~= nil then
			fn(k, dict[k]) -- inferred equivalent call
		end
	end
end

local PureComponent = Component:extend("PureComponent")

PureComponent.extend = Component.extend

setmetatable(PureComponent, {
	__newindex = handleNewLifecycle,
	__index = {
		isReactComponent = true,
		isPureReactComponent = true,
	},

	__tostring = function(self)
		return self.__componentName
	end,
})

return {
	Component = Component,
	PureComponent = PureComponent,
}