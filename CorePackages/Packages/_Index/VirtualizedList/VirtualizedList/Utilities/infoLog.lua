local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local console = LuauPolyfill.console

local function infoLog(...)
	return console.log(...)
end

return infoLog