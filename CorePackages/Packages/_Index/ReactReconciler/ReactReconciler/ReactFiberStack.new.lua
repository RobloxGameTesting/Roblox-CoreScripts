-- 5 of 5 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local console = require(Packages.Shared).console

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local NULL = {}

local valueStack = {}

local fiberStack

if ReactGlobals.__DEV__ then
	fiberStack = {}
end

local index = 0

local function createCursor(current)
	return { current = current }
end

local function isEmpty(): boolean
	return index == 0
end

local function pop(cursor, fiber)
	if index < 1 then
		if ReactGlobals.__DEV__ then
			console.error("Unexpected pop.")
		end
		return
	end

	if ReactGlobals.__DEV__ and fiber ~= fiberStack[index] then
		console.error("Unexpected Fiber popped.")
	end

	local value = valueStack[index]
	if value == NULL then
		cursor.current = nil
	else
		cursor.current = value
	end

	valueStack[index] = nil

	if ReactGlobals.__DEV__ then
		fiberStack[index] = nil
	end

	index -= 1
end

local function push(cursor, value, fiber)
	index += 1

	local stackValue = cursor.current
	if stackValue == nil then
		valueStack[index] = NULL
	else
		valueStack[index] = stackValue
	end

	if ReactGlobals.__DEV__ then
		fiberStack[index] = fiber
	end

	cursor.current = value
end

local function checkThatStackIsEmpty()
	if ReactGlobals.__DEV__ and index ~= 0 then
		console.error("Expected an empty stack. Something was not reset properly.")
	end
end

local function resetStackAfterFatalErrorInDev()
	if ReactGlobals.__DEV__ then
		index = 0

		table.clear(valueStack)
		table.clear(fiberStack)
	end
end

return {
	createCursor = createCursor,
	isEmpty = isEmpty,
	pop = pop,
	push = push,
	checkThatStackIsEmpty = checkThatStackIsEmpty,
	resetStackAfterFatalErrorInDev = resetStackAfterFatalErrorInDev,
}