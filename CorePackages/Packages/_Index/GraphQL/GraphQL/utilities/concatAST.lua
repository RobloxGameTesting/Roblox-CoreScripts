-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local ast = require(script.Parent.Parent.language.ast)

function concatAST(documents)
	local definitions = {}
	for _, doc in ipairs(documents) do
		definitions = Array.concat(definitions, doc.definitions)
	end
	return { kind = "Document", definitions = definitions }
end

return { concatAST = concatAST }