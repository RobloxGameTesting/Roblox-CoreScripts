-- 12 of 13 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local ReactGlobals = require(Package.ReactGlobals)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object
local Error = LuauPolyfill.Error

local __DEV__ = ReactGlobals.__DEV__

local __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ = ReactGlobals.__DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__

local console = require(Package.Shared).console

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberStacknew = require(script.Parent["ReactFiberStack.new"])

local isFiberMounted = require(script.Parent.ReactFiberTreeReflection).isFiberMounted

local disableLegacyContext = require(Package.Shared).ReactFeatureFlags.disableLegacyContext
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local getComponentName = require(Package.Shared).getComponentName
local checkPropTypes = require(Package.Shared).checkPropTypes

local createCursor = ReactFiberStacknew.createCursor
local push = ReactFiberStacknew.push
local pop = ReactFiberStacknew.pop

local warnedAboutMissingGetChildContext

if __DEV__ then
	warnedAboutMissingGetChildContext = {}
end

local emptyContextObject = {}
if __DEV__ then
	Object.freeze(emptyContextObject)
end

local contextStackCursor = createCursor(emptyContextObject)

local didPerformWorkStackCursor = createCursor(false)

local previousContext = emptyContextObject

local isContextProvider

local function getUnmaskedContext(workInProgress, Component, didPushOwnContextIfProvider: boolean)
	if didPushOwnContextIfProvider and isContextProvider(Component) then
		return previousContext
	end

	return contextStackCursor.current
end

local function cacheContext(workInProgress, unmaskedContext, maskedContext) -- 1 equivalent call inferred from this helper
	local instance = workInProgress.stateNode
	instance.__reactInternalMemoizedUnmaskedChildContext = unmaskedContext
	instance.__reactInternalMemoizedMaskedChildContext = maskedContext
end

local function getMaskedContext(workInProgress, unmaskedContext)
	local type_ = workInProgress.type

	if type(type_) == "function" then
		return unmaskedContext
	end

	local contextTypes = type_.contextTypes
	if not contextTypes then
		return emptyContextObject
	end

	local instance = workInProgress.stateNode
	if instance and instance.__reactInternalMemoizedUnmaskedChildContext == unmaskedContext then
		return instance.__reactInternalMemoizedMaskedChildContext
	end

	local context = {}
	for key, _ in contextTypes do
		context[key] = unmaskedContext[key]
	end

	if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		checkPropTypes(contextTypes, nil, context, "context", getComponentName(type_) or "Unknown")
	end

	if instance then
		cacheContext(workInProgress, unmaskedContext, context) -- inferred equivalent call
	end

	return context
end

local function hasContextChanged()
	if disableLegacyContext then
		return false
	end
	return didPerformWorkStackCursor.current
end

function isContextProvider(type_): boolean
	if type(type_) == "function" then
		return false
	end
	local childContextTypes = type_.childContextTypes
	return childContextTypes ~= nil
end

local function popContext(fiber)
	pop(didPerformWorkStackCursor, fiber)
	pop(contextStackCursor, fiber)
end

local function popTopLevelContextObject(fiber)
	pop(didPerformWorkStackCursor, fiber)
	pop(contextStackCursor, fiber)
end

local function pushTopLevelContextObject(fiber, context, didChange: boolean)
	if contextStackCursor.current ~= emptyContextObject then
		error(
			Error.new(
				"Unexpected context found on stack. This error is likely caused by a bug in React. Please file an issue."
			)
		)
	end

	push(contextStackCursor, context, fiber)
	push(didPerformWorkStackCursor, didChange, fiber)
end

local function processChildContext(fiber, type_, parentContext)
	local instance = fiber.stateNode
	local childContextTypes = type_.childContextTypes

	if instance.getChildContext == nil or type(instance.getChildContext) ~= "function" then
		if __DEV__ then
			local componentName = getComponentName(type_) or "Unknown"

			if not warnedAboutMissingGetChildContext[componentName] then
				warnedAboutMissingGetChildContext[componentName] = true
				console.error(
					"%s.childContextTypes is specified but there is no getChildContext() method on the instance. You can either define getChildContext() on %s or remove childContextTypes from it.",
					componentName,
					componentName
				)
			end
		end
		return parentContext
	end

	local childContext = instance:getChildContext()
	for contextKey, _ in childContext do
		if childContextTypes[contextKey] == nil then
			local name = getComponentName(type_) or "Unknown"
			error(
				Error.new(
					string.format(
						'%s.getChildContext(): key "%s" is not defined in childContextTypes.',
						name,
						contextKey
					)
				)
			)
		end
	end
	if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		checkPropTypes(childContextTypes, nil, childContext, "child context", getComponentName(type_) or "Unknown")
	end

	return Object.assign({}, parentContext, childContext)
end

local function pushContextProvider(workInProgress): boolean
	local instance = workInProgress.stateNode

	local memoizedMergedChildContext = instance and instance.__reactInternalMemoizedMergedChildContext
		or emptyContextObject

	previousContext = contextStackCursor.current
	push(contextStackCursor, memoizedMergedChildContext, workInProgress)
	push(didPerformWorkStackCursor, didPerformWorkStackCursor.current, workInProgress)

	return true
end

local function invalidateContextProvider(workInProgress, type_, didChange: boolean)
	local instance = workInProgress.stateNode

	if not instance then
		error(
			Error.new(
				"Expected to have an instance by this point. This error is likely caused by a bug in React. Please file an issue."
			)
		)
	end

	if didChange then
		local mergedContext = processChildContext(workInProgress, type_, previousContext)
		instance.__reactInternalMemoizedMergedChildContext = mergedContext

		pop(didPerformWorkStackCursor, workInProgress)
		pop(contextStackCursor, workInProgress)

		push(contextStackCursor, mergedContext, workInProgress)
	else
		pop(didPerformWorkStackCursor, workInProgress)
	end
	push(didPerformWorkStackCursor, didChange, workInProgress)
end

local function findCurrentUnmaskedContext(fiber)
	if fiber.tag ~= ClassComponent or not isFiberMounted(fiber) then
		error(
			Error.new(
				"Expected subtree parent to be a mounted class component. This error is likely caused by a bug in React. Please file an issue."
			)
		)
	end

	local node = fiber
	repeat
		if node.tag == HostRoot then
			return node.stateNode.context
		elseif node.tag == ClassComponent and node.type.childContextTypes ~= nil then
			return node.stateNode.__reactInternalMemoizedMergedChildContext
		end

		node = node.return_
	until node == nil

	error(
		Error.new(
			"Found unexpected detached subtree parent. This error is likely caused by a bug in React. Please file an issue."
		)
	)
end

return {
	emptyContextObject = emptyContextObject,
	getUnmaskedContext = getUnmaskedContext,
	cacheContext = cacheContext,
	getMaskedContext = getMaskedContext,
	hasContextChanged = hasContextChanged,
	popContext = popContext,
	popTopLevelContextObject = popTopLevelContextObject,
	pushTopLevelContextObject = pushTopLevelContextObject,
	processChildContext = processChildContext,
	isContextProvider = isContextProvider,
	pushContextProvider = pushContextProvider,
	invalidateContextProvider = invalidateContextProvider,
	findCurrentUnmaskedContext = findCurrentUnmaskedContext,
}