-- 2 of 2 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)

local function dispatchCommand(...)
	error("Not implemented. Dependencies used upstream aren't implemented")
end

local function codegenNativeCommands(options)
	local commandObj = {}

	for _, command in ipairs(options.supportedCommands) do
		commandObj[command] = function(p, ...)
			dispatchCommand(p, command, ...)
		end
	end

	return commandObj
end

return { default = codegenNativeCommands }