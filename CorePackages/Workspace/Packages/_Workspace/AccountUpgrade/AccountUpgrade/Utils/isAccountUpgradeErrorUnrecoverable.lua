local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")

local AccountUpgradeError = require(AccountUpgrade.AccountUpgradeError)

local set = {
	[AccountUpgradeError.AccountUpgradeDisabled] = true,
	[AccountUpgradeError.NotEligible] = true,
	[AccountUpgradeError.InvalidUpgradeType] = true,
	[AccountUpgradeError.FieldNotAllowedForUpgradeType] = true,
	[AccountUpgradeError.BirthdayRequired] = true,
	[AccountUpgradeError.AccountAlreadyUpgraded] = true,
}

local function isAccountUpgradeErrorUnrecoverable(key: number?): boolean
	return key ~= nil and set[key] == true
end

return isAccountUpgradeErrorUnrecoverable