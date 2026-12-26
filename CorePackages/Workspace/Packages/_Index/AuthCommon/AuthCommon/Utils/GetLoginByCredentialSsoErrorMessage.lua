local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)
local LoginErrorCodeSSO = require(AuthCommon.Enums.LoginErrorCodeSSO)

local FFlagEnableIllegalChildAccountLinkingErrorMessageOnSSO = require(AuthCommon.Flags.FFlagEnableIllegalChildAccountLinkingErrorMessageOnSSO)

local set = {
	[LoginErrorCodes.AccountLocked] = true,
	[LoginErrorCodes.EmptyAccountSwitchBlobRequired] = true,
	[LoginErrorCodes.ParentEmptyAccountSwitchBlobRequired] = true,
}

local function isXboxPlatform(platformAccountName: string?): boolean -- 3 equivalent calls inferred from this helper
	return string.find(platformAccountName or "", "Xbox", 1, true) ~= nil
end

local function isPlayStationPlatform(platformAccountName: string?): boolean -- 2 equivalent calls inferred from this helper
	return string.find(platformAccountName or "", "PlayStation", 1, true) ~= nil
end

local function withPlatform(p: string, platform: string?) -- 4 equivalent calls inferred from this helper
	return { p, platform = platform }
end

local function xboxErrorMessage(p: number, platformAccountName: string?, p2: string, p3: string)
	if p == LoginErrorCodes.IncorrectCValueOrPassword then
		return p2
	elseif p == LoginErrorCodes.MoreThanOneUsername or p == LoginErrorCodes.MultipleUsersPerCredential then
		return "Authentication.Login.Response.MoreThanOneUsername"
	elseif p == LoginErrorCodes.AccountNotVerified then
		return p3
	elseif p == LoginErrorCodes.ServiceUnavailable then
		return "Authentication.Login.Response.ServiceUnavailable"
	elseif p == LoginErrorCodeSSO.FloodedXbox then
		return "Authentication.TwoStepVerification.Response.TooManyAttempts"
	elseif p == LoginErrorCodeSSO.RobloxAccountAlreadyConnectedXbox then
		return withPlatform("Authentication.Login.Response.AlreadyLinked", platformAccountName) -- inferred equivalent call
	elseif p == LoginErrorCodeSSO.ExternalIdentityAlreadyConnectedXbox then
		return withPlatform("Authentication.Login.Response.PlatformAlreadyLinked", platformAccountName) -- inferred equivalent call
	elseif
		FFlagEnableIllegalChildAccountLinkingErrorMessageOnSSO
		and p == LoginErrorCodes.IllegalChildAccountLinking
	then
		return "Authentication.Login.LinkIllegalChildAccountLinking"
	end

	return "Authentication.Login.Response.SomethingWentWrong"
end

local function playstationErrorMessage(p: number, platformAccountName: string?, p2: string)
	if p == LoginErrorCodeSSO.IncorrectCValueOrPassword then
		return p2
	elseif p == LoginErrorCodeSSO.ExternalIdentityAlreadyConnected then
		return withPlatform("Authentication.Login.Response.PlatformAlreadyLinked", platformAccountName) -- inferred equivalent call
	elseif p == LoginErrorCodeSSO.FloodedPS then
		return "Authentication.TwoStepVerification.Response.TooManyAttempts"
	elseif p == LoginErrorCodeSSO.Require2FA then
		return "Authentication.Login.Response.Require2FAGeneric"
	elseif p == LoginErrorCodeSSO.RelinkingCooldown then
		return withPlatform("Authentication.Login.Response.RelinkingFreeze", platformAccountName) -- inferred equivalent call
	elseif
		require(AuthCommon.Flags.FFlagEnablePlayStationMultipleAccountsError)
		and isPlayStationPlatform(platformAccountName) -- inferred equivalent call
		and p == LoginErrorCodes.MultipleUsersPerCredential
	then
		return "Authentication.Login.Response.MoreThanOneUsername"
	end

	return "Authentication.Login.Response.SomethingWentWrong"
end

local function GetLoginByCredentialSsoErrorMessage(p: number, p2: string, p3: string)
	local platformAccountName = getAppFeaturePolicies().getPlatformAccountName()
	if isXboxPlatform(platformAccountName) then -- inferred equivalent call
		return xboxErrorMessage(p, platformAccountName, p2, p3)
	end

	return playstationErrorMessage(p, platformAccountName, p2)
end

local function getUiErrorCode(key: number): number?
	if isXboxPlatform(getAppFeaturePolicies().getPlatformAccountName()) and set[key] then -- inferred equivalent call
		return key
	end
	return nil
end

local function isMultipleAccountsError(p: number): boolean
	local platformAccountName = getAppFeaturePolicies().getPlatformAccountName()
	if isXboxPlatform(platformAccountName) and p == LoginErrorCodes.MultipleUsersPerCredential then -- inferred equivalent call
		return true
	end

	if
		require(AuthCommon.Flags.FFlagEnablePlayStationMultipleAccountsError)
		and isPlayStationPlatform(platformAccountName) -- inferred equivalent call
		and p == LoginErrorCodes.MultipleUsersPerCredential
	then
		return true
	end
	return false
end

return {
	getMessage = GetLoginByCredentialSsoErrorMessage,
	getUiErrorCode = getUiErrorCode,
	isMultipleAccountsError = isMultipleAccountsError,
}