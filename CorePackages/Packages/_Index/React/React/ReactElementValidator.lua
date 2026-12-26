-- 14 of 15 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array

local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local console = require(Package.Shared).console
local inspect = LuauPolyfill.util.inspect

local Shared = require(Package.Shared)

local isValidElementType = require(Package.Shared).isValidElementType
local getComponentName = require(Package.Shared).getComponentName
local ReactSymbols = require(Package.Shared).ReactSymbols
local getIteratorFn = ReactSymbols.getIteratorFn
local REACT_FORWARD_REF_TYPE = ReactSymbols.REACT_FORWARD_REF_TYPE
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE
local REACT_FRAGMENT_TYPE = ReactSymbols.REACT_FRAGMENT_TYPE
local REACT_ELEMENT_TYPE = ReactSymbols.REACT_ELEMENT_TYPE

local warnAboutSpreadingKeyToJSX = require(Package.Shared).ReactFeatureFlags.warnAboutSpreadingKeyToJSX
local checkPropTypes = require(Package.Shared).checkPropTypes
local ReactCurrentOwner = require(Package.Shared).ReactSharedInternals.ReactCurrentOwner

local ReactElement = require(script.Parent.ReactElement)
local isValidElement = ReactElement.isValidElement
local createElement = ReactElement.createElement
local cloneElement = ReactElement.cloneElement
local jsxDEV = ReactElement.jsxDEV

local setExtraStackFrame = require(Package.Shared).ReactSharedInternals.ReactDebugCurrentFrame.setExtraStackFrame

local describeUnknownElementTypeFrameInDEV = require(Package.Shared).ReactComponentStackFrame.describeUnknownElementTypeFrameInDEV

local ReactElementValidator = {}

local function setCurrentlyValidatingElement(element)
	if ReactGlobals.__DEV__ then
		if element then
			local owner = element._owner
			local ownerArgument
			if owner then
				ownerArgument = owner.type
			end
			local stack = describeUnknownElementTypeFrameInDEV(
				element.type,
				element._source,
				ownerArgument
			)

			setExtraStackFrame(stack)
		else
			setExtraStackFrame(nil)
		end
	end
end

local propTypesMisspellWarningShown

if ReactGlobals.__DEV__ then
	propTypesMisspellWarningShown = false
end

local function hasOwnProperty(props, key): boolean -- 1 equivalent call inferred from this helper
	return props[key] ~= nil
end

local function getDeclarationErrorAddendum()
	if ReactCurrentOwner.current then
		local name = getComponentName(ReactCurrentOwner.current.type)
		if name then
			return "\n\nCheck the render method of `" .. name .. "`."
		end
	end
	return ""
end

local function getSourceInfoErrorAddendum(source) -- 2 equivalent calls inferred from this helper
	if source ~= nil then
		local fileName = string.gsub(source.fileName, "^.*[\\/]", "")
		local lineNumber = source.lineNumber
		return "\n\nCheck your code at " .. fileName .. ":" .. lineNumber .. "."
	end
	return ""
end

local function getSourceInfoErrorAddendumForProps(elementProps) -- 1 equivalent call inferred from this helper
	if elementProps ~= nil then
		return getSourceInfoErrorAddendum(elementProps.__source) -- inferred equivalent call
	end
	return ""
end

local ownerHasKeyUseWarning = {}

local function getCurrentComponentErrorInfo(parentType)
	local flag = false
	local info

	if ReactCurrentOwner.current then
		local name = getComponentName(ReactCurrentOwner.current.type)
		if name then
			info = "\n\nCheck the render method of `" .. name .. "`."
			flag = true
		end
	end

	if not flag then
		info = ""
	end

	if not Boolean.toJSBoolean(info) then
		local parentName
		if typeof(parentType) == "string" then
			parentName = parentType
		elseif typeof(parentType) == "table" then
			parentName = parentType.displayName or parentType.name
		end

		if not parentName and typeof(parentType) == "function" then
			local functionName = debug.info(parentType, "n")

			parentName = if functionName ~= "" then functionName else nil
		end

		if parentName then
			info = string.format(
				"\n\nCheck the top-level render call using <%s>.",
				parentName
			)
		end
	end
	return info
end

local function validateExplicitKey(element, parentType, tableKey)
	if element._store == nil or element._store.validated then
		return
	end

	element._store.validated = true

	if (element.key ~= nil) ~= (tableKey ~= nil) then
		return
	end

	local currentComponentErrorInfo = getCurrentComponentErrorInfo(parentType)
	if ownerHasKeyUseWarning[currentComponentErrorInfo] then
		return
	end
	ownerHasKeyUseWarning[currentComponentErrorInfo] = true

	local childOwner = ""
	if element and element._owner and element._owner ~= ReactCurrentOwner.current then
		childOwner = string.format(
			" It was passed a child from %s.",
			tostring(getComponentName(element._owner.type))
		)
	end

	if ReactGlobals.__DEV__ then
		if ReactGlobals.__DEV__ then
			if element then
				local owner = element._owner
				local ownerArgument
				if owner then
					ownerArgument = owner.type
				end
				local stack = describeUnknownElementTypeFrameInDEV(
					element.type,
					element._source,
					ownerArgument
				)

				setExtraStackFrame(stack)
			else
				setExtraStackFrame(nil)
			end
		end

		if element.key ~= nil and tableKey ~= nil then
			console.error(
				'Child element received a "key" prop ("%s") in addition to a key in the "children" table of its parent ("%s"). Please provide only one key definition. When both are present, the "key" prop will take precedence.%s%s See https://reactjs.org/link/warning-keys for more information.',
				tostring(element.key),
				tostring(tableKey),
				currentComponentErrorInfo,
				childOwner
			)
		else
			console.error(
				'Each child in a list should have a unique "key" prop.%s%s See https://reactjs.org/link/warning-keys for more information.',
				currentComponentErrorInfo,
				childOwner
			)
		end

		if ReactGlobals.__DEV__ then
			setExtraStackFrame(nil)
		end
	end
end

local function validateChildKeys(node, parentType)
	if typeof(node) ~= "table" then
		return
	end

	if Array.isArray(node) then
		for i = 1, #node do
			local child = node[i]
			if isValidElement(child) then
				validateExplicitKey(child, parentType)
			end
		end
	elseif isValidElement(node) then
		if node._store then
			node._store.validated = true
		end
	elseif node then
		local iteratorFn = getIteratorFn(node)
		if typeof(iteratorFn) == "function" and iteratorFn ~= node.entries then
			local iterator = iteratorFn(node)
			local step = iterator.next()
			while not step.done do
				if isValidElement(step.value) then
					validateExplicitKey(step.value, parentType, step.key)
				end

				step = iterator.next()
			end
		end
	end
end

local function validatePropTypes(element)
	if ReactGlobals.__DEV__ or ReactGlobals.__DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		local type = element.type
		if type == nil or typeof(type) == "string" then
			return
		end

		if typeof(type) == "function" then
			return
		end

		local propTypes, validateProps

		if typeof(type) ~= "table" then
			return
		end

		propTypes = type.propTypes
		validateProps = type.validateProps

		if propTypes or validateProps then
			local name = getComponentName(type)

			checkPropTypes(propTypes, validateProps, element.props, "prop", name, element)
		elseif type.PropTypes ~= nil and not propTypesMisspellWarningShown then
			propTypesMisspellWarningShown = true

			local name = getComponentName(type)
			console.error(
				"Component %s declared `PropTypes` instead of `propTypes`. Did you misspell the property assignment?",
				name or "Unknown"
			)
		end

		if type.getDefaultProps ~= nil then
			console.error(
				"getDefaultProps is only used on classic React.createClass definitions. Use a static property named `defaultProps` instead."
			)
		end
	end
end

local function validateFragmentProps(fragment)
	if ReactGlobals.__DEV__ then
		local keys = Object.keys(fragment.props)
		for i = 1, #keys do
			local key = keys[i]
			if key ~= "children" and key ~= "key" then
				if ReactGlobals.__DEV__ then
					if fragment then
						local owner = fragment._owner
						local ownerArgument
						if owner then
							ownerArgument = owner.type
						end
						local stack = describeUnknownElementTypeFrameInDEV(
							fragment.type,
							fragment._source,
							ownerArgument
						)

						setExtraStackFrame(stack)
					else
						setExtraStackFrame(nil)
					end
				end

				console.error(
					"Invalid prop `%s` supplied to `React.Fragment`. React.Fragment can only have `key` and `children` props.",
					key
				)

				if not ReactGlobals.__DEV__ then
					break
				end

				setExtraStackFrame(nil)
				break
			end
		end

		if fragment.ref ~= nil then
			if ReactGlobals.__DEV__ then
				if fragment then
					local owner = fragment._owner
					local ownerArgument
					if owner then
						ownerArgument = owner.type
					end
					local stack = describeUnknownElementTypeFrameInDEV(
						fragment.type,
						fragment._source,
						ownerArgument
					)

					setExtraStackFrame(stack)
				else
					setExtraStackFrame(nil)
				end
			end

			console.error("Invalid attribute `ref` supplied to `React.Fragment`.")

			if ReactGlobals.__DEV__ then
				setExtraStackFrame(nil)
			end
		end
	end
end

local function jsxWithValidation(type, props, key, isStaticChildren, source, self)
	local validType = isValidElementType(type)

	if not validType then
		local info = ""
		if type == nil or typeof(type) == "table" and #Object.keys(type) == 0 then
			info ..= " You likely forgot to export your component from the file it's defined in, or you might have mixed up default and named imports."
		end
		local sourceInfo = getSourceInfoErrorAddendum(source) -- inferred equivalent call
		if sourceInfo then
			info ..= sourceInfo
		else
			local flag = false
			local typeString = info
			local text

			if ReactCurrentOwner.current then
				local name = getComponentName(ReactCurrentOwner.current.type)
				if name then
					text = "\n\nCheck the render method of `" .. name .. "`."
					flag = true
				end
			end

			if not flag then
				text = ""
			end

			info = typeString .. text
		end

		local typeString

		if type == nil then
			typeString = "nil"
		elseif Array.isArray(type) then
			typeString = "array"
		elseif typeof(type) == "table" and type["$$typeof"] == REACT_ELEMENT_TYPE then
			typeString = string.format("<%s />", getComponentName(type.type) or "Unknown")
			info ..= " Did you accidentally export a JSX literal or Element instead of a component?"
		else
			typeString = typeof(type)
			info ..= "\n" .. inspect(type)
		end

		if ReactGlobals.__DEV__ then
			console.error(
				"React.jsx: type is invalid -- expected a string (for built-in components) or a class/function (for composite components) but got: %s.%s",
				typeString,
				info
			)
		end
	end

	local element = jsxDEV(type, props, key, source, self)

	if element == nil then
		return element
	end

	if validType then
		local children = props.children
		if children ~= nil then
			if isStaticChildren then
				if Array.isArray(children) then
					for i = 1, #children do
						validateChildKeys(children[i], type)
					end

					Object.freeze(children)
				elseif ReactGlobals.__DEV__ then
					console.error(
						"React.jsx: Static children should always be an array. You are likely explicitly calling React.jsxs or React.jsxDEV. Use the Babel transform instead."
					)
				end
			else
				validateChildKeys(children, type)
			end
		end
	end

	if ReactGlobals.__DEV__ and warnAboutSpreadingKeyToJSX and hasOwnProperty(props, "key") then -- inferred equivalent call
		console.error(
			"React.jsx: Spreading a key to JSX is a deprecated pattern. Explicitly pass a key after spreading props in your JSX call. E.g. <%s {...props} key={key} />",
			getComponentName(type) or "ComponentName"
		)
	end

	if type == REACT_FRAGMENT_TYPE then
		validateFragmentProps(element)
	else
		validatePropTypes(element)
	end

	return element
end
ReactElementValidator.jsxWithValidation = jsxWithValidation

function ReactElementValidator.jsxWithValidationStatic(type, props, key)
	return jsxWithValidation(type, props, key, true)
end

function ReactElementValidator.jsxWithValidationDynamic(type, props, key)
	return jsxWithValidation(type, props, key, false)
end

function ReactElementValidator.createElementWithValidation(type_, props, ...)
	local validType = isValidElementType(type_)

	if not validType then
		local info = ""
		if type_ == nil or typeof(type_) == "table" and #Object.keys(type_) == 0 then
			info ..= " You likely forgot to export your component from the file it's defined in, or you might have mixed up default and named imports."
		end
		local sourceInfo = getSourceInfoErrorAddendumForProps(props) -- inferred equivalent call
		if sourceInfo then
			info ..= sourceInfo
		else
			local flag = false
			local typeString = info
			local text

			if ReactCurrentOwner.current then
				local name = getComponentName(ReactCurrentOwner.current.type)
				if name then
					text = "\n\nCheck the render method of `" .. name .. "`."
					flag = true
				end
			end

			if not flag then
				text = ""
			end

			info = typeString .. text
		end

		local typeString

		if type_ == nil then
			typeString = "nil"
		elseif Array.isArray(type_) then
			typeString = "array"
		elseif type_ ~= nil and typeof(type_) == "table" and type_["$$typeof"] == REACT_ELEMENT_TYPE then
			typeString = string.format(
				"<%s />",
				getComponentName(type_.type) or "Unknown"
			)
			info ..= " Did you accidentally export a JSX literal or Element instead of a component?"
		else
			typeString = typeof(type_)
			if type_ ~= nil then
				info ..= "\n" .. inspect(type_)
			end
		end

		if ReactGlobals.__DEV__ then
			console.error(
				"React.createElement: type is invalid -- expected a string (for built-in components) or a class/function (for composite components) but got: %s.%s",
				typeString,
				info
			)
		end
	end

	local element = createElement(type_, props, ...)

	if element == nil then
		return element
	end

	if validType then
		for i = 1, select("#", ...) do
			validateChildKeys(select(i, ...), type_)
		end
	end

	if type_ == REACT_FRAGMENT_TYPE then
		validateFragmentProps(element)
	else
		validatePropTypes(element)
	end

	return element
end

function ReactElementValidator.cloneElementWithValidation(element, props, ...)
	local arguments = { element, props, ... }
	local newElement = cloneElement(element, props, ...)
	for i = 3, #arguments do
		validateChildKeys(arguments[i], newElement.type)
	end
	validatePropTypes(newElement)
	return newElement
end

return ReactElementValidator