local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local types = require(PurchasePrompt.types)

local namespaces = {
	[Enum.InfoType.GamePass] = "GamePass",
	[Enum.InfoType.Product] = "DeveloperProduct",
}

local function getInGameItemProductIdentifier(key, p)
	local namespace = namespaces[key]
	if namespace == nil then
		return nil
	end
	if p == nil then
		return nil
	end

	local targetIdentifier = tostring(p)
	if targetIdentifier == "" then
		return nil
	end

	return {
		namespace = namespace,
		targetIdentifier = targetIdentifier,
	}
end

return getInGameItemProductIdentifier