local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")

local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)
local getPioneerAccountUpgradeAvailability = require(script.Parent.getPioneerAccountUpgradeAvailability)

local getPioneerAccountUpgradeAvailabilities = {
	[AccountUpgradeFlow.Pioneer] = getPioneerAccountUpgradeAvailability,
	[AccountUpgradeFlow.PioneerU13] = getPioneerAccountUpgradeAvailability,
}

local function getAvailability(key)
	local getPioneerAccountUpgradeAvailability = getPioneerAccountUpgradeAvailabilities[key]
	assert(getPioneerAccountUpgradeAvailability ~= nil, `Unsupported account upgrade flow: {key}`)
	return getPioneerAccountUpgradeAvailability()
end

return getAvailability