local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local AuthLocalStorageKeys = require(AuthCommon.Enums.AuthLocalStorageKeys)
local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local GetFFlagEnableMultiPageSignup = require(parent.SharedFlags).GetFFlagEnableMultiPageSignup

local PreviousAccountEntry = require(AuthCommon.Utils.PreviousAccountEntry)
local ExperienceService = require(parent.ExperienceService)
local GameParams = ExperienceService.GameParams

local _ = { passkeySignupName = "PasskeySignupName" }

local AppStorageUtilities = {}

function AppStorageUtilities.setRobloxLocaleId(robloxLocaleId)
	AppStorageService:SetItem(AuthLocalStorageKeys.RobloxLocaleId, robloxLocaleId)
end

function AppStorageUtilities.setGameLocaleId(gameLocaleId)
	AppStorageService:SetItem(AuthLocalStorageKeys.GameLocaleId, gameLocaleId)
end

function AppStorageUtilities.getAuthenticatedTheme()
	return AppStorageService:GetItem(AuthLocalStorageKeys.AuthenticatedTheme)
end

function AppStorageUtilities.setAuthenticatedTheme(authenticatedTheme)
	AppStorageService:SetItem(AuthLocalStorageKeys.AuthenticatedTheme, authenticatedTheme)
end

function AppStorageUtilities.getAccountBlob()
	if game:GetEngineFeature("AccountSwitchFeatureEnabled") then
		return AppStorageService:GetItem(AuthLocalStorageKeys.AccountBlob) or ""
	end
	return ""
end

function AppStorageUtilities.setAccountBlob(value: string?)
	if game:GetEngineFeature("AccountSwitchFeatureEnabled") then
		AppStorageService:SetItem(AuthLocalStorageKeys.AccountBlob, value or "")
	end
end

function AppStorageUtilities.getDefaultUsername()
	return AppStorageService:GetItem(AuthLocalStorageKeys.CredentialValue)
end

function AppStorageUtilities.getSignupActionRequired()
	return AppStorageService:GetItem(AuthLocalStorageKeys.SignupActionRequired)
end

function AppStorageUtilities.setSignupActionRequired(signupActionRequired)
	AppStorageService:SetItem(AuthLocalStorageKeys.SignupActionRequired, signupActionRequired)
end

function AppStorageUtilities.getAccountSwitcherMetadataMap()
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		return AppStorageService:GetItem(AuthLocalStorageKeys.AccountSwitcherMetadataMap) or ""
	end
	return ""
end

function AppStorageUtilities.setAccountSwitcherMetadataMap(value: string?)
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		AppStorageService:SetItem(AuthLocalStorageKeys.AccountSwitcherMetadataMap, value or "")
	end
end

function AppStorageUtilities.setAccountSwitchStartupQueryParams(accountSwitchStartupQueryParams)
	if typeof(accountSwitchStartupQueryParams) == "table" then
		accountSwitchStartupQueryParams = HttpService:JSONEncode(accountSwitchStartupQueryParams)
	end

	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		local value

		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			value = { AccountSwitchStartupQueryParams = accountSwitchStartupQueryParams }
		else
			value = HttpService:JSONDecode(accountSwitcherMetadataMap)
			value.AccountSwitchStartupQueryParams = accountSwitchStartupQueryParams
		end

		AppStorageUtilities.setAccountSwitcherMetadataMap(HttpService:JSONEncode(value))
	end
end

function AppStorageUtilities.clearAccountSwitchStartupGameParams()
	AppStorageUtilities.setAccountSwitchStartupQueryParams("")
end

function AppStorageUtilities.getAccountSwitchStartupGameParams()
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			return nil
		end
		local decoded = HttpService:JSONDecode(accountSwitcherMetadataMap)
		if
			decoded == nil
			or decoded == ""
			or next(decoded) == nil
			or next(decoded) == ""
			or decoded.AccountSwitchTargetUsername == nil
		then
			return nil
		end

		local accountSwitchStartupQueryParams = decoded.AccountSwitchStartupQueryParams
		if accountSwitchStartupQueryParams == nil or accountSwitchStartupQueryParams == "" then
			return nil
		end

		accountSwitchStartupQueryParams = HttpService:JSONDecode(accountSwitchStartupQueryParams)

		local function fn(accountSwitchStartupQueryParam: string): boolean | number | string | nil -- 1 equivalent call inferred from this helper
			local number = tonumber(accountSwitchStartupQueryParam)

			if number then
				return number
			end

			if accountSwitchStartupQueryParam == "true" then
				return true
			elseif accountSwitchStartupQueryParam == "false" then
				return false
			end

			return accountSwitchStartupQueryParam
		end

		local gameParams = GameParams.fromParams(accountSwitchStartupQueryParams)

		for k, accountSwitchStartupQueryParam in pairs(accountSwitchStartupQueryParams) do
			gameParams[k] = fn(accountSwitchStartupQueryParam) -- inferred equivalent call
		end

		return gameParams
	end
	return nil
end

function AppStorageUtilities.getAccountSwitchTargetUsername()
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			return ""
		end
		local decoded = HttpService:JSONDecode(accountSwitcherMetadataMap)
		if
			decoded == nil
			or decoded == ""
			or next(decoded) == nil
			or next(decoded) == ""
			or decoded.AccountSwitchTargetUsername == nil
		then
			return ""
		end
		return decoded.AccountSwitchTargetUsername
	end
	return ""
end

function AppStorageUtilities.setAccountSwitchTargetUsername(accountSwitchTargetUsername)
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		local value

		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			value = { AccountSwitchTargetUsername = accountSwitchTargetUsername }
		else
			value = HttpService:JSONDecode(accountSwitcherMetadataMap)
			value.AccountSwitchTargetUsername = accountSwitchTargetUsername
		end
		AppStorageUtilities.setAccountSwitcherMetadataMap(HttpService:JSONEncode(value))
	end
end

function AppStorageUtilities.getAccountSwitchStatus()
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			return ""
		end

		local decoded = HttpService:JSONDecode(accountSwitcherMetadataMap)
		if
			decoded == nil
			or decoded == ""
			or next(decoded) == nil
			or next(decoded) == ""
			or decoded.AccountSwitchStatus == nil
		then
			return ""
		end
		return decoded.AccountSwitchStatus
	end
	return ""
end

function AppStorageUtilities.setAccountSwitchStatus(accountSwitchStatus)
	if game:GetEngineFeature("AccountSwitcherMetadataMapKeyAvailable") then
		local accountSwitcherMetadataMap = AppStorageUtilities.getAccountSwitcherMetadataMap()
		local value

		if accountSwitcherMetadataMap == nil or accountSwitcherMetadataMap == "" then
			value = { AccountSwitchStatus = accountSwitchStatus }
		else
			value = HttpService:JSONDecode(accountSwitcherMetadataMap)
			value.AccountSwitchStatus = accountSwitchStatus
		end
		AppStorageUtilities.setAccountSwitcherMetadataMap(HttpService:JSONEncode(value))
	end
end

function AppStorageUtilities.getMultipageSignupMetadataMap()
	return AppStorageService:GetItem(AuthLocalStorageKeys.MultipageSignupMetadataMap) or ""
end

function AppStorageUtilities.setMultipageSignupMetadataMap(value: string?)
	AppStorageService:SetItem(AuthLocalStorageKeys.MultipageSignupMetadataMap, value or "")
end

function AppStorageUtilities.getIncompleteSignupUserId()
	local multipageSignupMetadataMap = AppStorageUtilities.getMultipageSignupMetadataMap()
	if multipageSignupMetadataMap == nil or multipageSignupMetadataMap == "" then
		return ""
	end
	local decoded = HttpService:JSONDecode(multipageSignupMetadataMap)
	if
		decoded == nil
		or decoded == ""
		or next(decoded) == nil
		or next(decoded) == ""
		or decoded.IncompleteSignupUserId == nil
	then
		return ""
	end
	return decoded.IncompleteSignupUserId
end

function AppStorageUtilities.setIncompleteSignupUserId(incompleteSignupUserId: string)
	if GetFFlagEnableMultiPageSignup() then
		local multipageSignupMetadataMap = AppStorageUtilities.getMultipageSignupMetadataMap()
		local value

		if multipageSignupMetadataMap == nil or multipageSignupMetadataMap == "" then
			value = { IncompleteSignupUserId = incompleteSignupUserId }
		else
			value = HttpService:JSONDecode(multipageSignupMetadataMap)
			value.IncompleteSignupUserId = incompleteSignupUserId
		end
		AppStorageUtilities.setMultipageSignupMetadataMap(HttpService:JSONEncode(value))
	end
end

function AppStorageUtilities.getIncompleteSignupUsername()
	local multipageSignupMetadataMap = AppStorageUtilities.getMultipageSignupMetadataMap()
	if multipageSignupMetadataMap == nil or multipageSignupMetadataMap == "" then
		return ""
	end
	local decoded = HttpService:JSONDecode(multipageSignupMetadataMap)
	if
		decoded == nil
		or decoded == ""
		or next(decoded) == nil
		or next(decoded) == ""
		or decoded.IncompleteSignupUsername == nil
	then
		return ""
	end
	return decoded.IncompleteSignupUsername
end

function AppStorageUtilities.setIncompleteSignupUsername(incompleteSignupUsername: string)
	if GetFFlagEnableMultiPageSignup() then
		local multipageSignupMetadataMap = AppStorageUtilities.getMultipageSignupMetadataMap()
		local value

		if multipageSignupMetadataMap == nil or multipageSignupMetadataMap == "" then
			value = { IncompleteSignupUsername = incompleteSignupUsername }
		else
			value = HttpService:JSONDecode(multipageSignupMetadataMap)
			value.IncompleteSignupUsername = incompleteSignupUsername
		end
		AppStorageUtilities.setMultipageSignupMetadataMap(HttpService:JSONEncode(value))
	end
end

function getMultiPageSignupKey(key: string)
	local multipageSignupMetadataMap = AppStorageUtilities.getMultipageSignupMetadataMap()
	if multipageSignupMetadataMap == nil or multipageSignupMetadataMap == "" then
		return ""
	end
	local decoded = HttpService:JSONDecode(multipageSignupMetadataMap)
	if decoded == nil or decoded == "" or next(decoded) == nil or next(decoded) == "" or decoded[key] == nil then
		return ""
	end
	return decoded[key]
end

function setMultiPageSignupKey(key: string, multiPageSignupKey: string)
	if game:GetEngineFeature("MultipageSignupMetadataMapKeyAvailable") then
		local multipageSignupMetadataMap = AppStorageUtilities.getMultipageSignupMetadataMap()
		local value

		if multipageSignupMetadataMap == nil or multipageSignupMetadataMap == "" then
			value = { [key] = multiPageSignupKey }
		else
			value = HttpService:JSONDecode(multipageSignupMetadataMap)
			value[key] = multiPageSignupKey
		end
		AppStorageUtilities.setMultipageSignupMetadataMap(HttpService:JSONEncode(value))
	end
end

function AppStorageUtilities.getPasskeySignupUsername()
	return getMultiPageSignupKey("PasskeySignupName")
end

function AppStorageUtilities.setPasskeySignupUsername(passkeySignupUsername: string)
	setMultiPageSignupKey("PasskeySignupName", passkeySignupUsername)
end

function AppStorageUtilities.getPreviousAccountsList()
	if game:GetEngineFeature("PreviousAccountsListAvailable") then
		local item = AppStorageService:GetItem(AuthLocalStorageKeys.PreviousAccountsList) or ""

		return if item == "" then {} else HttpService:JSONDecode(item)
	end

	return {}
end

function AppStorageUtilities.setPreviousAccountsList(value)
	if game:GetEngineFeature("PreviousAccountsListAvailable") then
		local json = HttpService:JSONEncode(value)
		AppStorageService:SetItem(AuthLocalStorageKeys.PreviousAccountsList, json)

		AppStorageService:Flush()
	end
end

function AppStorageUtilities.getLastSuccessfulSignInMethod()
	if game:GetEngineFeature("LastSuccessfulSignInMethodKeyAvailable") then
		return AppStorageService:GetItem(AuthLocalStorageKeys.LastSuccessfulSignInMethod)
	end
	return ""
end

function AppStorageUtilities.setLastSuccessfulSignInMethod(lastSuccessfulSignInMethod: string)
	if game:GetEngineFeature("LastSuccessfulSignInMethodKeyAvailable") then
		AppStorageService:SetItem(AuthLocalStorageKeys.LastSuccessfulSignInMethod, lastSuccessfulSignInMethod)
	end
end

function AppStorageUtilities.setDiscoveryClientFallbackCache(discoveryClientFallbackCache: string)
	if game:GetEngineFeature("UniversalAppDiscoveryClientFallbackCacheStorageKey") then
		AppStorageService:SetItem(AuthLocalStorageKeys.DiscoveryClientFallbackCache, discoveryClientFallbackCache)
	end
end

function AppStorageUtilities.flush()
	AppStorageService:Flush()
end

return AppStorageUtilities