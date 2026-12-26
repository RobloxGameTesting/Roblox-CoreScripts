local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local ImplementsAbstractType = {}
local GraphQL = require(Package.GraphQL)

local doTypesOverlap = GraphQL.doTypesOverlap
local isCompositeType = GraphQL.isCompositeType

local types = require(script.Parent.types)

function ImplementsAbstractType.implementsAbstractType(p, p2, p3)
	if p3 == nil or p2 == nil then
		return false
	elseif p2 == p3 then
		return true
	end
	local toJSBoolean = Boolean.toJSBoolean
	local compositeType = isCompositeType(p2)
	if toJSBoolean(
		if Boolean.toJSBoolean(compositeType) then isCompositeType(p3) else compositeType
	) then
		return doTypesOverlap(p, p2, p3)
	end

	return false
end

return ImplementsAbstractType