-- 16 of 17 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Error = LuauPolyfill.Error

local __DEV__ = ReactGlobals.__DEV__

local console = require(Package.Shared).console
local Shared = require(Package.Shared)

local ReactLazy = require(script.Parent.ReactLazy)

local getComponentName = require(Package.Shared).getComponentName

local REACT_ELEMENT_TYPE = require(Package.Shared).ReactSymbols.REACT_ELEMENT_TYPE
local ReactCurrentOwner = require(Package.Shared).ReactSharedInternals.ReactCurrentOwner

local RESERVED_PROPS = {
	key = true,
	ref = true,
	__self = true,
	__source = true,
}

local specialPropKeyWarningShown, specialPropRefWarningShown, didWarnAboutStringRefs

if __DEV__ then
	didWarnAboutStringRefs = {}
end

local Module = {}

local function hasValidRef(config): boolean -- 2 equivalent calls inferred from this helper
	if __DEV__ and config.ref ~= nil and type(config.ref) == "table" and config.ref.isReactWarning then
		return false
	end

	return config.ref ~= nil
end

local function hasValidKey(config): boolean -- 2 equivalent calls inferred from this helper
	if __DEV__ and config.key ~= nil and type(config.key) == "table" and config.key.isReactWarning then
		return false
	end

	return config.key ~= nil
end

local reactWarning = { isReactWarning = true }

local function defineKeyPropWarningGetter(props, displayName: string)
	local function warnAboutAccessingKey()
		if __DEV__ and not specialPropKeyWarningShown then
			specialPropKeyWarningShown = true
			console.error(
				"%s: `key` is not a prop. Trying to access it will result in `nil` being returned. If you need to access the same value within the child component, you should pass it as a different prop. (https://reactjs.org/link/special-props)",
				displayName
			)
		end
	end

	props.key = nil
	setmetatable(props, {
		__index = function(_, key)
			if key == "key" then
				if __DEV__ and not specialPropKeyWarningShown then
					specialPropKeyWarningShown = true
					console.error(
						"%s: `key` is not a prop. Trying to access it will result in `nil` being returned. If you need to access the same value within the child component, you should pass it as a different prop. (https://reactjs.org/link/special-props)",
						displayName
					)
				end

				return reactWarning
			end

			return nil
		end,
	})
end

local function defineRefPropWarningGetter(props, displayName: string)
	local function warnAboutAccessingRef()
		if __DEV__ and not specialPropRefWarningShown then
			specialPropRefWarningShown = true
			console.error(
				"%s: `ref` is not a prop. Trying to access it will result in `nil` being returned. If you need to access the same value within the child component, you should pass it as a different prop. (https://reactjs.org/link/special-props)",
				displayName
			)
		end
	end

	props.ref = nil
	setmetatable(props, {
		__index = function(_, key)
			if key == "ref" then
				if __DEV__ and not specialPropRefWarningShown then
					specialPropRefWarningShown = true
					console.error(
						"%s: `ref` is not a prop. Trying to access it will result in `nil` being returned. If you need to access the same value within the child component, you should pass it as a different prop. (https://reactjs.org/link/special-props)",
						displayName
					)
				end

				return reactWarning
			end

			return nil
		end,
	})
end

local function warnIfStringRefCannotBeAutoConverted(config)
	if __DEV__ and type(config.ref) == "string" and ReactCurrentOwner.current then
		local componentName = getComponentName(ReactCurrentOwner.current.type)

		if not didWarnAboutStringRefs[componentName] then
			error(
				string.format(
					'Component "%s" contains the string ref "%s". Support for string refs has been removed. We recommend using useRef() or createRef() instead. Learn more about using refs safely here: https://reactjs.org/link/strict-mode-string-ref',
					componentName or "Unknown",
					config.ref
				)
			)
		end
	end
end

local function ReactElement(type_, key, ref, self, source, owner, props)
	local element = {
		type = type_,
		key = key,
		ref = ref,
		props = props,
		_owner = owner,
	}

	element["$$typeof"] = REACT_ELEMENT_TYPE

	if __DEV__ then
		local nonEnumerable = { validated = false }
		element._store = setmetatable({}, {
			__index = nonEnumerable,
			__newindex = function(table, key, value)
				if key == "validated" then
					nonEnumerable.validated = value
				else
					rawset(table, key, value)
				end
			end,
		})

		setmetatable(element, {
			__index = {
				_self = self,
				_source = source,
			},
		})
	end

	return element
end

function Module.jsx(_, _, _)
	error("JSX is currently unsupported")
end

function Module.jsxDEV(type, config, maybeKey, source, self)
	error("JSX is currently unsupported")

	return nil
end

function Module.createElement(type_, config, ...)
	local props = if config ~= nil then table.clone(config) else {}

	local key
	local ref

	local source

	if config ~= nil then
		if hasValidRef(config) then -- inferred equivalent call
			ref = config.ref

			if __DEV__ then
				warnIfStringRefCannotBeAutoConverted(config)
			end
		end

		if hasValidKey(config) then -- inferred equivalent call
			local configKey = config.key

			if type(configKey) == "number" then
				key = configKey
			else
				key = tostring(configKey)
			end
		end

		source = if config.__source ~= nil then config.__source else nil

		if props.key ~= nil then
			props.key = nil
		end
		if props.ref ~= nil then
			props.ref = nil
		end
		if props.__self ~= nil then
			props.__self = nil
		end
		if props.__source ~= nil then
			props.__source = nil
		end
	end

	local childrenLength = select("#", ...)

	if childrenLength == 1 then
		props.children = select(1, ...)
	elseif childrenLength > 1 then
		local childArray = table.create(childrenLength)
		for i = 1, childrenLength do
			local toInsert = select(i, ...)
			table.insert(childArray, toInsert)
		end

		if __DEV__ then
			table.freeze(childArray)
		end

		props.children = childArray
	end

	if type(type_) == "table" and type_.defaultProps then
		local defaultProps = type_.defaultProps

		for propName, _ in defaultProps do
			if props[propName] == nil then
				props[propName] = defaultProps[propName]
			end
		end
	end

	if __DEV__ then
		if key or ref then
			local displayName
			if type(type_) == "function" then
				displayName = debug.info(type_, "n") or "<function>"
			elseif type(type_) == "table" then
				displayName = type_.displayName or type_.name or "Unknown"
			else
				displayName = type_
			end

			if key then
				defineKeyPropWarningGetter(props, displayName)
			end

			if ref then
				defineRefPropWarningGetter(props, displayName)
			end
		end

		if source == nil then
			source = {
				fileName = debug.info(3, "s"),
				lineNumber = debug.info(3, "l"),
			}
		end
	end

	return ReactElement(
		type_,
		key,
		ref,
		nil,
		source,
		ReactCurrentOwner.current,
		props
	)
end

function Module.cloneAndReplaceKey(oldElement, newKey)
	local newElement = ReactElement(
		oldElement.type,
		newKey,
		oldElement.ref,
		oldElement._self,
		oldElement._source,
		oldElement._owner,
		oldElement.props
	)
	return newElement
end

function Module.cloneElement(element, config, ...)
	if element == nil then
		error(
			Error.new(
				"React.cloneElement(...): The argument must be a React element, but you passed " .. tostring(element)
			)
		)
	end

	local elementProps = element.props
	local props = if elementProps ~= nil then table.clone(elementProps) else {}

	local key = element.key
	local ref = element.ref

	local source = element._source

	local owner = element._owner

	if config ~= nil then
		local configRef = config.ref
		if configRef ~= nil then
			ref = configRef
			owner = ReactCurrentOwner.current
		else
			hasValidRef(config) -- inferred equivalent call
		end

		local configKey = config.key

		if configKey ~= nil then
			if type(configKey) == "number" then
				key = configKey
			else
				key = configKey or "nil"
			end
		else
			hasValidKey(config) -- inferred equivalent call
		end
	end

	local elementType = element.type
	local defaultProps = if type(elementType) == "table" then elementType.defaultProps else nil

	if config ~= nil then
		for propName, _ in config do
			if config[propName] ~= nil and not RESERVED_PROPS[propName] then
				if config[propName] == nil and defaultProps ~= nil then
					props[propName] = defaultProps[propName]
				else
					props[propName] = config[propName]
				end
			end
		end
	end

	local childrenLength = select("#", ...)

	if childrenLength == 1 then
		props.children = select(1, ...)
	elseif childrenLength > 1 then
		props.children = { ... }
	end

	return ReactElement(
		element.type,
		key,
		ref,
		nil,
		source,
		owner,
		props
	)
end

function Module.isValidElement(object): boolean
	return type(object) == "table" and object["$$typeof"] == REACT_ELEMENT_TYPE
end

return Module