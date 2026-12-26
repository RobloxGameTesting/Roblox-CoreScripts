-- 7 of 7 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)

local Error = LuauPolyfill.Error
local inspect = LuauPolyfill.util.inspect

local ReactFeatureFlags = require(script.Parent.ReactFeatureFlags)
local filterInternalStackFrames = ReactFeatureFlags.filterInternalStackFrames

local REACT_PACKAGE_NAMES = {
	"React",
	"ReactDevtoolsShared",
	"ReactNoopRenderer",
	"ReactReconciler",
	"ReactRefresh",
	"ReactRoblox",
	"RoactCompat",
	"Scheduler",
	"Shared",
}

local reactPackagePrefixes

local function getReactPackagePrefixes()
	if _G.ENVIRONMENT == "PRODUCTION" then
		return {}
	end

	if reactPackagePrefixes then
		return reactPackagePrefixes
	end

	local reactPackagePrefixes_ = {}

	for _, packageName in REACT_PACKAGE_NAMES do
		local package = Packages.Parent:FindFirstChild(packageName)
		if package then
			local packagePath = package:GetFullName():gsub("^game%.", "")
			table.insert(reactPackagePrefixes_, packagePath)
		end
	end

	reactPackagePrefixes = reactPackagePrefixes_
	return reactPackagePrefixes_
end

local function isInternalFrame(source: string): boolean -- 2 equivalent calls inferred from this helper
	local prefixes = getReactPackagePrefixes()

	for _, prefix in prefixes do
		if string.sub(source, 1, #prefix) == prefix then
			return true
		end
	end

	return false
end

local function buildStackString(level: number)
	local stack = ""

	local handledFirstSource = false
	local shouldFilter = false

	for i = level + 1, math.huge do
		local source, line, fnName = debug.info(i, "sln")
		if not source then
			break
		end

		if source == "[C]" then
			continue
		end

		if not handledFirstSource then
			shouldFilter = not isInternalFrame(source) -- inferred equivalent call
			handledFirstSource = true
		end

		if not shouldFilter or not isInternalFrame(source) then -- inferred equivalent call
			stack ..= `{source}:{line} function {fnName or "?"}\n`
		end
	end

	stack = string.gsub(stack, "\n$", "")

	return stack
end

local function describeError(text)
	if typeof(text) == "string" then
		local _, endOfStackFrame = string.find(text, ":[%d]+: ")
		local message = if endOfStackFrame then string.sub(text, endOfStackFrame + 1) else text

		local err = LuauPolyfill.Error.new(message)
		if filterInternalStackFrames then
			err.stack = buildStackString(2)
		else
			err.stack = debug.traceback(nil, 2)
		end
		return err
	end
	return text
end

local function errorToString(error_)
	if typeof(error_) == "table" then
		return if error_.message and error_.stack
			then "\n------ Error caught by React ------\n" .. error_.message .. "\n------ Error caught by React ------\n" .. tostring(error_.stack)
			else inspect(error_)
	end
	return (inspect(error_))
end

local function parseReactError(error_: string)
	local split = string.split(error_, "\n------ Error caught by React ------\n")

	if #split == 3 then
		local rethrow, message, stack = table.unpack(split)

		local newError = Error.new(message)
		newError.stack = stack

		return newError, rethrow
	end

	local newError = Error.new(error_)
	newError.stack = nil

	return newError, ""
end

return {
	describeError = describeError,
	errorToString = errorToString,
	parseReactError = parseReactError,
	__ERROR_DIVIDER = "\n------ Error caught by React ------\n",
}