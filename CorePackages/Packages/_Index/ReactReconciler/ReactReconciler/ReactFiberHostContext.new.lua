-- 5 of 5 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberStack = require(script.Parent["ReactFiberStack.new"])

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)

local getChildHostContext = ReactFiberHostConfig.getChildHostContext
local getRootHostContext = ReactFiberHostConfig.getRootHostContext
local createCursor = ReactFiberStack.createCursor
local push = ReactFiberStack.push
local pop = ReactFiberStack.pop

local NO_CONTEXT = {}

local contextStackCursor = createCursor(NO_CONTEXT)
local contextFiberStackCursor = createCursor(NO_CONTEXT)

local rootInstanceStackCursor = createCursor(NO_CONTEXT)

function requiredContext(current)
	return current
end

function getRootHostContainer()
	return rootInstanceStackCursor.current
end

function pushHostContainer(fiber, nextRootInstance)
	push(rootInstanceStackCursor, nextRootInstance, fiber)

	push(contextFiberStackCursor, fiber, fiber)

	push(contextStackCursor, NO_CONTEXT, fiber)
	local nextRootContext = getRootHostContext(nextRootInstance)

	pop(contextStackCursor, fiber)
	push(contextStackCursor, nextRootContext, fiber)
end

function popHostContainer(fiber)
	pop(contextStackCursor, fiber)
	pop(contextFiberStackCursor, fiber)
	pop(rootInstanceStackCursor, fiber)
end

function getHostContext()
	return contextStackCursor.current
end

function pushHostContext(fiber)
	local rootInstance = requiredContext(rootInstanceStackCursor.current)
	local context = requiredContext(contextStackCursor.current)
	local nextContext = getChildHostContext(context, fiber.type, rootInstance)

	if context == nextContext then
		return
	end

	push(contextFiberStackCursor, fiber, fiber)
	push(contextStackCursor, nextContext, fiber)
end

function popHostContext(fiber)
	if contextFiberStackCursor.current ~= fiber then
		return
	end

	pop(contextStackCursor, fiber)
	pop(contextFiberStackCursor, fiber)
end

return {
	getHostContext = getHostContext,
	getRootHostContainer = getRootHostContainer,
	popHostContainer = popHostContainer,
	popHostContext = popHostContext,
	pushHostContainer = pushHostContainer,
	pushHostContext = pushHostContext,
}