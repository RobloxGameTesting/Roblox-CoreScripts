local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")

local AccountUpgradeField = require(AccountUpgrade.AccountUpgradeField)
local FlowSpec = require(AccountUpgrade.FlowSpec)

local function resolveFieldStates(p)
	local fieldStates = {}

	for _, optionalField in ipairs(p.spec.optionalFields) do
		fieldStates[optionalField] = {
			isUnlocked = true,
			blockingField = nil,
		}
	end

	local blockingField

	for _, requiredField in ipairs(p.spec.requiredFields) do
		fieldStates[requiredField] = {
			isUnlocked = blockingField == nil,
			blockingField = blockingField,
		}

		if not p.isSatisfied[requiredField] and blockingField == nil then
			blockingField = requiredField
		end
	end

	return fieldStates
end

return resolveFieldStates