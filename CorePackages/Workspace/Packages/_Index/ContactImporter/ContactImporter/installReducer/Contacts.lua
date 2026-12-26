local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)

local RoduxContacts = dependencies.RoduxContacts
local llama = dependencies.llama

local result = RoduxContacts.installReducer()

return function(p, p2)
	return llama.List.reduce({ p2 }, result, p)
end