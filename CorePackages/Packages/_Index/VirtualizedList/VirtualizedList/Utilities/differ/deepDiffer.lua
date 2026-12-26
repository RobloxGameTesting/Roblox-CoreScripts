-- 3 of 3 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local logListeners

local function unstable_setLogListeners(p)
	logListeners = p
end

local function deepDiffer(one, two, maxDepthOrOptions_, maybeOptions): boolean
	local maxDepthOrOptions = if maxDepthOrOptions_ ~= nil then maxDepthOrOptions_ else -1

	local options = if typeof(maxDepthOrOptions) == "number" then maybeOptions else maxDepthOrOptions

	local maxDepth = if typeof(maxDepthOrOptions) == "number" then maxDepthOrOptions else -1

	if maxDepth == 0 then
		return true
	end

	if one == two then
		return false
	end
	if typeof(one) == "function" and typeof(two) == "function" then
		local optionsContainsUnsafelyIgnoreFunctions = options ~= nil and options.unsafelyIgnoreFunctions ~= nil

		local unsafelyIgnoreFunctions
		if options ~= nil and optionsContainsUnsafelyIgnoreFunctions then
			unsafelyIgnoreFunctions = options.unsafelyIgnoreFunctions
		end

		if unsafelyIgnoreFunctions == nil then
			if
				logListeners ~= nil
				and Boolean.toJSBoolean(logListeners.onDifferentFunctionsIgnored)
				and (not Boolean.toJSBoolean(options) or not optionsContainsUnsafelyIgnoreFunctions)
			then
				logListeners.onDifferentFunctionsIgnored(debug.info(one, "n"), debug.info(two, "n"))
			end
			unsafelyIgnoreFunctions = true
		end
		return not unsafelyIgnoreFunctions
	end
	if typeof(one) ~= "table" or one == nil then
		return one ~= two
	end
	if typeof(two) ~= "table" or two == nil then
		return true
	end

	if Array.isArray(one) ~= Array.isArray(two) then
		return true
	end
	if Array.isArray(one) then
		if #two ~= #one then
			return true
		end

		for ii = 1, #one do
			if deepDiffer(one[ii], two[ii], maxDepth - 1, options) then
				return true
			end
		end
	else
		for key in pairs(one) do
			if deepDiffer(one[key], two[key], maxDepth - 1, options) then
				return true
			end
		end

		for key in pairs(two) do
			if one[key] == nil and two[key] ~= nil then
				return true
			end
		end
	end
	return false
end

return setmetatable({ unstable_setLogListeners = unstable_setLogListeners }, {
	__call = function(_self, one, two, maxDepthOrOptions_, maybeOptions)
		return deepDiffer(one, two, maxDepthOrOptions_, maybeOptions)
	end,
})