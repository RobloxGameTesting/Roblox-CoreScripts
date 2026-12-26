-- 3 of 3 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local ReactFiberStack = require(script.Parent["ReactFiberStack.new"])

local createCursor = ReactFiberStack.createCursor
local push = ReactFiberStack.push
local pop = ReactFiberStack.pop

local exports = {}

exports.InvisibleParentSuspenseContext = 1

exports.ForceSuspenseFallback = 2

local suspenseStackCursor = createCursor(0)
exports.suspenseStackCursor = suspenseStackCursor

function exports.hasSuspenseContext(parentContext: number, flag: number): boolean
	return bit32.band(parentContext, flag) ~= 0
end

function exports.setDefaultShallowSuspenseContext(defaultShallowSuspenseContext: number): number
	return bit32.band(defaultShallowSuspenseContext, 1)
end

function exports.setShallowSuspenseContext(parentContext: number, shallowContext: number): number
	return bit32.bor(bit32.band(parentContext, 1), shallowContext)
end

function exports.addSubtreeSuspenseContext(a: number, b: number): number
	return bit32.bor(a, b)
end

function exports.pushSuspenseContext(p, p2: number)
	push(suspenseStackCursor, p2, p)
end

function exports.popSuspenseContext(p)
	pop(suspenseStackCursor, p)
end

return exports