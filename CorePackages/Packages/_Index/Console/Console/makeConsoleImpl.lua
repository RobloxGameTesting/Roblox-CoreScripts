-- 9 of 10 functions are the same as in Console 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local inspect = require(parent2.Collections).inspect

return function()
	local console = {}
	local indentDepth = 0

	local function indent(): string -- 7 equivalent calls inferred from this helper
		return string.rep("  ", indentDepth)
	end

	function console.log(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		print(indent() .. message) -- inferred equivalent call
	end

	function console.debug(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		print(indent() .. message) -- inferred equivalent call
	end

	function console.info(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		print(indent() .. message) -- inferred equivalent call
	end

	function console.warn(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		warn(indent() .. message) -- inferred equivalent call
	end

	function console.error(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		warn(indent() .. message) -- inferred equivalent call
	end

	function console.group(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		print(indent() .. message) -- inferred equivalent call
		indentDepth += 1
	end

	function console.groupCollapsed(content, ...)
		local message
		if typeof(content) == "string" then
			message = string.format(content, ...)
		else
			message = inspect(content)
		end

		print(indent() .. message) -- inferred equivalent call
		indentDepth += 1
	end

	function console.groupEnd()
		if indentDepth > 0 then
			indentDepth -= 1
		end
	end

	return console
end