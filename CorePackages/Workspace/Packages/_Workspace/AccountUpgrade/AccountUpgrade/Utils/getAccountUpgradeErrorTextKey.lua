local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")

local AccountUpgradeError = require(AccountUpgrade.AccountUpgradeError)

local dict = {
	[AccountUpgradeError.InvalidBirthday] = "Authentication.SignUp.Response.InvalidBirthday",
	[AccountUpgradeError.InvalidUsername] = "Authentication.SignUp.Label.ErrorsWithUsername",
	[AccountUpgradeError.InvalidPassword] = "Authentication.SignUp.Response.PasswordComplexity",
	[AccountUpgradeError.InvalidEmailAddress] = "Authentication.SignUp.Response.InvalidEmail",
}

local function getAccountUpgradeErrorTextKey(key: number?)
	if key == nil then
		return "Authentication.SignUp.Response.ErrorTryAgain2"
	end

	return dict[key] or "Authentication.SignUp.Response.ErrorTryAgain2"
end

return getAccountUpgradeErrorTextKey