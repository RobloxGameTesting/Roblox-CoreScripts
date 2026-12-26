local CommonMark = script:FindFirstAncestor("CommonMark")
local DefinitionMap = require(CommonMark.node.DefinitionMap)

local Definitions = {}
Definitions.__index = Definitions

function Definitions.new()
	return setmetatable({ _definitionsByType = {} }, Definitions)
end

function Definitions:addDefinitions(definition)
	local map = self:getMap(definition:getType())
	if map == nil then
		self._definitionsByType[definition:getType()] = definition
	else
		map:addAll(definition)
	end
end

function Definitions:getDefinition(p: string, p2: string)
	local map = self:getMap(p)
	if map == nil then
		return nil
	end
	return map:get(p2)
end

function Definitions:getMap(key: string)
	return self._definitionsByType[key]
end

return Definitions