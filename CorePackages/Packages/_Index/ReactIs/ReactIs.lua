-- 5 of 5 functions are the same as in ReactIs 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local console = require(Packages.Shared).console

local exports = {}

local sharedReactSymbolsModule = require(Packages.Shared).ReactSymbols

local REACT_CONTEXT_TYPE = sharedReactSymbolsModule.REACT_CONTEXT_TYPE
local REACT_ELEMENT_TYPE = sharedReactSymbolsModule.REACT_ELEMENT_TYPE
local REACT_FORWARD_REF_TYPE = sharedReactSymbolsModule.REACT_FORWARD_REF_TYPE
local REACT_FRAGMENT_TYPE = sharedReactSymbolsModule.REACT_FRAGMENT_TYPE
local REACT_LAZY_TYPE = sharedReactSymbolsModule.REACT_LAZY_TYPE
local REACT_MEMO_TYPE = sharedReactSymbolsModule.REACT_MEMO_TYPE
local REACT_PORTAL_TYPE = sharedReactSymbolsModule.REACT_PORTAL_TYPE
local REACT_PROFILER_TYPE = sharedReactSymbolsModule.REACT_PROFILER_TYPE
local REACT_PROVIDER_TYPE = sharedReactSymbolsModule.REACT_PROVIDER_TYPE
local REACT_STRICT_MODE_TYPE = sharedReactSymbolsModule.REACT_STRICT_MODE_TYPE
local REACT_SUSPENSE_TYPE = sharedReactSymbolsModule.REACT_SUSPENSE_TYPE
local REACT_SUSPENSE_LIST_TYPE = sharedReactSymbolsModule.REACT_SUSPENSE_LIST_TYPE

local isValidElementType = require(Packages.Shared).isValidElementType

local REACT_BINDING_TYPE = sharedReactSymbolsModule.REACT_BINDING_TYPE

local SafeFlags = require(Packages.SafeFlags)

local FFlagReactIsProtectedTypeOf = SafeFlags.createGetFFlag("ReactIsProtectedTypeOf", false)()

local function typeOf(object)
	if typeof(object) == "table" and object ~= nil then
		local __typeof

		if FFlagReactIsProtectedTypeOf then
			local couldIndex
			couldIndex, __typeof = pcall(function()
				return object["$$typeof"]
			end)

			if not couldIndex then
				return nil
			end
		else
			__typeof = object["$$typeof"]
		end

		if __typeof == REACT_ELEMENT_TYPE then
			local __type = object.type

			if
				__type == REACT_FRAGMENT_TYPE
				or __type == REACT_PROFILER_TYPE
				or __type == REACT_STRICT_MODE_TYPE
				or __type == REACT_SUSPENSE_TYPE
				or __type == REACT_SUSPENSE_LIST_TYPE
			then
				return __type
			end

			local __typeofType = __type and typeof(__type) == "table" and __type["$$typeof"]

			if
				__typeofType == REACT_CONTEXT_TYPE
				or __typeofType == REACT_FORWARD_REF_TYPE
				or __typeofType == REACT_LAZY_TYPE
				or __typeofType == REACT_MEMO_TYPE
				or __typeofType == REACT_PROVIDER_TYPE
			then
				return __typeofType
			end
			return __typeof
		end

		if __typeof == REACT_PORTAL_TYPE or __typeof == REACT_BINDING_TYPE then
			return __typeof
		end
	end

	return nil
end
exports.typeOf = typeOf

exports.ContextConsumer = REACT_CONTEXT_TYPE

exports.ContextProvider = REACT_PROVIDER_TYPE

exports.Element = REACT_ELEMENT_TYPE

exports.ForwardRef = REACT_FORWARD_REF_TYPE

exports.Fragment = REACT_FRAGMENT_TYPE

exports.Lazy = REACT_LAZY_TYPE

exports.Memo = REACT_MEMO_TYPE

exports.Portal = REACT_PORTAL_TYPE

exports.Profiler = REACT_PROFILER_TYPE

exports.StrictMode = REACT_STRICT_MODE_TYPE

exports.Suspense = REACT_SUSPENSE_TYPE

exports.Binding = sharedReactSymbolsModule.REACT_BINDING_TYPE

exports.isValidElementType = isValidElementType
local hasWarnedAboutDeprecatedIsAsyncMode = false
local hasWarnedAboutDeprecatedIsConcurrentMode = false
function exports.isAsyncMode(object): boolean
	if ReactGlobals.__DEV__ and not hasWarnedAboutDeprecatedIsAsyncMode then
		hasWarnedAboutDeprecatedIsAsyncMode = true
		console.warn(
			"The ReactIs.isAsyncMode() alias has been deprecated, and will be removed in React 18+."
		)
	end

	return false
end

function exports.isConcurrentMode(object): boolean
	if ReactGlobals.__DEV__ and not hasWarnedAboutDeprecatedIsConcurrentMode then
		hasWarnedAboutDeprecatedIsConcurrentMode = true
		console.warn(
			"The ReactIs.isConcurrentMode() alias has been deprecated, and will be removed in React 18+."
		)
	end

	return false
end

function exports.isContextConsumer(object): boolean
	return typeOf(object) == REACT_CONTEXT_TYPE
end

function exports.isContextProvider(object): boolean
	return typeOf(object) == REACT_PROVIDER_TYPE
end

function exports.isElement(object): boolean
	return typeof(object) == "table" and object ~= nil and object["$$typeof"] == REACT_ELEMENT_TYPE
end

function exports.isForwardRef(object): boolean
	return typeOf(object) == REACT_FORWARD_REF_TYPE
end

function exports.isFragment(object): boolean
	return typeOf(object) == REACT_FRAGMENT_TYPE
end

function exports.isLazy(object): boolean
	return typeOf(object) == REACT_LAZY_TYPE
end

function exports.isMemo(object): boolean
	return typeOf(object) == REACT_MEMO_TYPE
end

function exports.isPortal(object): boolean
	return typeOf(object) == REACT_PORTAL_TYPE
end

function exports.isProfiler(object): boolean
	return typeOf(object) == REACT_PROFILER_TYPE
end

function exports.isStrictMode(object): boolean
	return typeOf(object) == REACT_STRICT_MODE_TYPE
end

function exports.isSuspense(object): boolean
	return typeOf(object) == REACT_SUSPENSE_TYPE
end

function exports.isBinding(object): boolean
	return typeOf(object) == REACT_BINDING_TYPE
end

return exports