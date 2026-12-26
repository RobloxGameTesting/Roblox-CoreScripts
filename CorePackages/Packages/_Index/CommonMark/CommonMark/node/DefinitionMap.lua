local CommonMark = script:FindFirstAncestor("CommonMark")
local Escaping = require(CommonMark.internal.util.Escaping)

local DefinitionMap = {}
DefinitionMap.__index = DefinitionMap

function DefinitionMap.new(kind: string)
	return setmetatable({ _type = kind, _keys = {}, _definitions = {} }, DefinitionMap)
end

local function putIfAbsentNormalized(p, key: string, definition) -- 2 equivalent calls inferred from this helper
	local definition2 = p._definitions[key]
	if definition2 ~= nil then
		return definition2
	end
	table.insert(p._keys, key)
	p._definitions[key] = definition
	return nil
end

function DefinitionMap:getType()
	return self._type
end

function DefinitionMap.addAll(p, p2)
	for _, key in ipairs(p2._keys) do
		putIfAbsentNormalized(p, key, p2._definitions[key]) -- inferred equivalent call
	end
end

function DefinitionMap.putIfAbsent(p, p2: string, definition)
	return putIfAbsentNormalized(p, Escaping.normalizeLabelContent(p2), definition) -- inferred equivalent call
end

function DefinitionMap:get(p: string)
	local labelContent = Escaping.normalizeLabelContent(p)
	return self._definitions[labelContent]
end

function DefinitionMap:keySet()
	return table.clone(self._keys)
end

function DefinitionMap:values()
	local definitions = table.create(#self._keys)
	for i, key in ipairs(self._keys) do
		definitions[i] = self._definitions[key]
	end
	return definitions
end

return DefinitionMap