local parent = script.Parent.Parent
local SelectionSets = {}
local GraphQL = require(parent.GraphQL)

local parse = GraphQL.parse

local Interfaces = require(script.Parent.Interfaces)

function SelectionSets.parseSelectionSet(p: string, value)
	local definition = parse(p, value).definitions[1]

	return definition.selectionSet
end

return SelectionSets