local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local resolveSduiPolicyField = require(SduiCoreSystem.ClientBinding.resolveSduiPolicyField)

local function checkSingleField(p, value): boolean -- 1 equivalent call inferred from this helper
	if type(value) ~= "string" then
		return false
	end
	local sduiPolicyField, v = resolveSduiPolicyField(p, value)
	if sduiPolicyField then
		return not not v
	end
	local rawPolicy = p.getRawPolicy()
	return rawPolicy ~= nil and not not rawPolicy[value]
end

local function checkAppPolicyCondition(condition, list): boolean
	if condition == nil or type(list) ~= "table" then
		return false
	end
	if #list == 0 then
		return false
	end

	for _, item in list do
		if not checkSingleField(condition, item) then -- inferred equivalent call
			return false
		end
	end

	return true
end

return checkAppPolicyCondition