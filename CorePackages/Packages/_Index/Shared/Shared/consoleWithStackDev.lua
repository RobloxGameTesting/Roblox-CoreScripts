-- 4 of 4 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local LuauPolyfill = require(Packages.LuauPolyfill)
local console = LuauPolyfill.console
local Array = LuauPolyfill.Array

local ReactSharedInternals = require(script.Parent.ReactSharedInternals)

local printWarning

local exports = {}
function exports.warn(format, ...)
	if ReactGlobals.__DEV__ then
		printWarning("warn", format, { ... })
	end
end
function exports.error(format, ...)
	if ReactGlobals.__DEV__ then
		printWarning("error", format, { ... })
	end
end

function printWarning(level, format, args)
	if ReactGlobals.__DEV__ then
		local ReactDebugCurrentFrame = ReactSharedInternals.ReactDebugCurrentFrame
		local stack = ReactDebugCurrentFrame.getStackAddendum()

		if stack ~= "" then
			format ..= "%s"

			args = Array.slice(args, 1)
			table.insert(args, stack)
		end

		local argsWithFormat = Array.map(args, tostring)

		table.insert(argsWithFormat, 1, "Warning: " .. format)

		console[level](unpack(argsWithFormat))
	end
end

return exports