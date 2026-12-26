-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local function printPathArray(path): string
	local keys = {}
	for i = 1, #path do
		local key = path[i]
		keys[i] = typeof(key) == "number" and "[" .. tostring(key) .. "]" or "." .. key
	end
	return table.concat(keys, "")
end

return { printPathArray = printPathArray }