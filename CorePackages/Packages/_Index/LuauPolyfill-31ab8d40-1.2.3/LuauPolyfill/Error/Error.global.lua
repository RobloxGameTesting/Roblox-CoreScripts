-- 7 of 7 functions are the same as in LuauPolyfill 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local LuauPolyfill = script.Parent.Parent
local Packages = LuauPolyfill.Parent

local ES7Types = require(Packages.ES7Types)

local Error = {}

Error.__index = Error
function Error:__tostring()
	return getmetatable(Error).__tostring(self)
end

local function __createError(message: string?)
	local self = setmetatable({
		name = "Error",
		message = message or "",
	}, Error)
	Error.__captureStackTrace(self, 4)
	return self
end

function Error.new(message: string?)
	local self = setmetatable({
		name = "Error",
		message = message or "",
	}, Error)
	Error.__captureStackTrace(self, 4)
	return self
end

function Error.captureStackTrace(err_, options)
	Error.__captureStackTrace(err_, 3, options)
end

function Error.__captureStackTrace(err_, level: number, options)
	if typeof(options) == "function" then
		local stack = debug.traceback(nil, level)
		local functionName = debug.info(options, "n")
		local sourceFilePath = debug.info(options, "s")

		local espacedSourceFilePath = string.gsub(sourceFilePath, "([%(%)%.%%%+%-%*%?%[%^%$])", "%%%1")
		local beg = string.find(stack, espacedSourceFilePath .. ":%d* function " .. functionName)
		local end_
		if beg ~= nil then
			local _, finish = string.find(stack, "\n", beg + 1)
			end_ = finish
		end
		if end_ ~= nil then
			stack = string.sub(stack, end_ + 1)
		end
		err_.__stack = stack
	else
		err_.__stack = debug.traceback(nil, level)
	end
	Error.__recalculateStacktrace(err_)
end

function Error.__recalculateStacktrace(err_)
	local message = err_.message
	local name = err_.name or "Error"

	local errName = name .. (if message ~= nil and message ~= "" then ": " .. message else "")
	local stack = if err_.__stack then err_.__stack else ""

	err_.stack = errName .. "\n" .. stack
end

return setmetatable(Error, {
	__call = function(_, ...)
		local self = setmetatable({
			name = "Error",
			message = ... or "",
		}, Error)
		Error.__captureStackTrace(self, 4)
		return self
	end,

	__tostring = function(self): string
		if self.name ~= nil then
			if self.message and self.message ~= "" then
				return string.format("%s: %s", tostring(self.name), tostring(self.message))
			end
			return tostring(self.name)
		end
		return tostring("Error")
	end,
})