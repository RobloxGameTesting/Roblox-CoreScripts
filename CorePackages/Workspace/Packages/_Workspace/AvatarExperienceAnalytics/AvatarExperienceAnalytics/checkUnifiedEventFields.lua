local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)

local function hasValidValue(payloadKeyCheck, value): boolean -- 1 equivalent call inferred from this helper
	local toEnum = payloadKeyCheck.toEnum
	if toEnum ~= nil then
		return type(value) == "number" and toEnum(value) ~= nil
	end
	local luauType = payloadKeyCheck.luauType
	return luauType == nil or type(value) == luauType
end

local function hasValidValues(dict): boolean
	for k, payloadKeyCheck in UnifiedEventTypes.PayloadKeyChecks do
		local value = dict[k]
		if value ~= nil and not hasValidValue(payloadKeyCheck, value) then -- inferred equivalent call
			return false
		end
	end
	return true
end

local function hasAll(dict, required): boolean -- 1 equivalent call inferred from this helper
	for _, item in required do
		if dict[item] == nil then
			return false
		end
	end
	return true
end

local function hasAny(dict, items): boolean -- 2 equivalent calls inferred from this helper
	for _, item in items do
		if dict[item] ~= nil then
			return true
		end
	end
	return false
end

local function hasAction(payloadShape, action): boolean -- 1 equivalent call inferred from this helper
	for _, action2 in payloadShape.actions do
		if action2 == action then
			return true
		end
	end
	return false
end

local function matchesShape(p, action, payloadShape)
	if
		not hasAction(payloadShape, action) -- inferred equivalent call
		or not hasAll(p, payloadShape.required) -- inferred equivalent call
		or hasAny(p, payloadShape.forbidden) -- inferred equivalent call
	then
		return false
	end
	local anyOf = payloadShape.anyOf
	return anyOf == nil or hasAny(p, anyOf) -- inferred equivalent call
end

local function checkUnifiedEventFields(p): boolean
	if not hasValidValues(p) then
		return false
	end
	for _, payloadShape in UnifiedEventTypes.PayloadShapes do
		if matchesShape(p, p.action, payloadShape) then
			return true
		end
	end
	return false
end

return checkUnifiedEventFields