-- 7 of 8 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local Shared = require(Package.Shared)

local invariant = require(Package.Shared).invariant

local ReactSymbols = require(Package.Shared).ReactSymbols
local getIteratorFn = ReactSymbols.getIteratorFn
local REACT_ELEMENT_TYPE = ReactSymbols.REACT_ELEMENT_TYPE
local REACT_PORTAL_TYPE = ReactSymbols.REACT_PORTAL_TYPE

local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array

local ReactElement = require(script.Parent.ReactElement)
local isValidElement = ReactElement.isValidElement
local cloneAndReplaceKey = ReactElement.cloneAndReplaceKey

local function escape(key: string) -- 1 equivalent call inferred from this helper
	local escapedString = string.gsub(key, "=", "=0")
	escapedString = string.gsub(escapedString, ":", "=2")
	return "$" .. escapedString
end

local function escapeUserProvidedKey(childKey: string): string -- 1 equivalent call inferred from this helper
	return childKey
end

local function getElementKey(element, index: number) -- 3 equivalent calls inferred from this helper
	if typeof(element) == "table" and element ~= nil and element.key ~= nil then
		return escape(tostring(element.key)) -- inferred equivalent call
	end

	return tostring(index)
end

local function mapIntoArray(children, array, escapedPrefix: string, nameSoFar: string, callback)
	local type = typeof(children)

	if type == "nil" or type == "boolean" or type == "userdata" then
		children = nil
	end

	local invokeCallback = false

	if children == nil or type == "string" or type == "number" then
		invokeCallback = true
	elseif type == "table" then
		local childrenType = children["$$typeof"]

		if childrenType == REACT_ELEMENT_TYPE or childrenType == REACT_PORTAL_TYPE then
			invokeCallback = true
		end
	end

	if invokeCallback then
		local mappedChild = callback(children)
		local childKey = if nameSoFar == "" then "." .. getElementKey(children, 1) else nameSoFar -- inferred equivalent call

		if Array.isArray(mappedChild) then
			local escapedChildKey = ""
			if childKey ~= nil then
				escapedChildKey = escapeUserProvidedKey(childKey) .. "/" -- inferred equivalent call
			end
			mapIntoArray(mappedChild, array, escapedChildKey, "", function(p)
				return p
			end)
		elseif mappedChild ~= nil then
			if isValidElement(mappedChild) then
				local mappedChildKey = mappedChild.key
				mappedChild = cloneAndReplaceKey(
					mappedChild,
					escapedPrefix
						.. (if mappedChildKey and (not children or children.key ~= mappedChildKey) then tostring(mappedChildKey) .. "/" else "")
						.. childKey
				)
			end
			table.insert(array, mappedChild)
		end
		return 1
	end

	local subtreeCount = 0
	local nextNamePrefix = nameSoFar == "" and "." or nameSoFar .. ":"

	if Array.isArray(children) then
		for i = 1, #children do
			local child = children[i]
			subtreeCount += mapIntoArray(
				child,
				array,
				escapedPrefix,
				nextNamePrefix .. getElementKey(child, i), -- inferred equivalent call
				callback
			)
		end
	else
		local iteratorFn = getIteratorFn(children)
		if typeof(iteratorFn) == "function" then
			local iterator = iteratorFn(children)

			local ii = 1
			local step = iterator.next()
			while not step.done do
				local child = step.value
				local nextName = nextNamePrefix .. getElementKey(child, ii) -- inferred equivalent call
				ii += 1
				subtreeCount += mapIntoArray(
					child,
					array,
					escapedPrefix,
					nextName,
					callback
				)
				step = iterator.next()
			end
		end
	end

	return subtreeCount
end

local function mapChildren(children, func, context)
	if children == nil then
		return nil
	end
	local result = {}
	local count = 1
	mapIntoArray(children, result, "", "", function(child)
		local mapFuncResult = func(child, count)
		count += 1
		return mapFuncResult
	end)
	return result
end

local function countChildren(children)
	local count = 0
	mapChildren(children, function()
		count += 1
	end)

	return count
end

local function forEachChildren(children, callback, context)
	mapChildren(children, function(...)
		callback(...)
	end, context)
end

local function toArray(children)
	return mapChildren(children, function(p)
		return p
	end) or {}
end

local function onlyChild(children)
	invariant(
		isValidElement(children),
		"React.Children.only expected to receive a single React element child."
	)
	return children
end

return {
	forEach = forEachChildren,
	map = mapChildren,
	count = countChildren,
	only = onlyChild,
	toArray = toArray,
}