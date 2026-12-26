local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local AmpUpsell = require(parent.AmpUpsell)
local AmpApiProvider = AmpUpsell.AmpApiProvider
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum

local FFlagAccountUpgradeInExpGate = require(AccountUpgrade.Flags.FFlagAccountUpgradeInExpGate)
local FStringAccountUpgradeAmpFeatureName = require(AccountUpgrade.Flags.FStringAccountUpgradeAmpFeatureName)
local FStringAccountUpgradeAmpNameSpace = require(AccountUpgrade.Flags.FStringAccountUpgradeAmpNameSpace)

local function malformedAvailability(result) -- 3 equivalent calls inferred from this helper
	return {
		granted = false,
		access = if type(result) == "table" and type(result.access) == "string" then result.access else "Malformed",
	}
end

local function getPioneerAccountUpgradeAvailability()
	if not FFlagAccountUpgradeInExpGate then
		return { granted = false, access = "Disabled" }
	end

	local FStringAccountUpgradeAmpFeatureName2 = FStringAccountUpgradeAmpFeatureName
	local FStringAccountUpgradeAmpNameSpace2 = FStringAccountUpgradeAmpNameSpace

	if FStringAccountUpgradeAmpFeatureName2 == "" or FStringAccountUpgradeAmpNameSpace2 == "" then
		return { granted = false, access = "Misconfigured" }
	end

	local success, result = pcall(function()
		return AmpApiProvider.getFeatureAccess(
			{ FStringAccountUpgradeAmpFeatureName2 },
			FStringAccountUpgradeAmpNameSpace2
		)
	end)

	if not success then
		return { granted = false, access = AccessResponseEnum.Error }
	end

	if type(result) ~= "table" then
		return malformedAvailability(result) -- inferred equivalent call
	end

	local featureAccessList = result.featureAccessList
	if type(featureAccessList) ~= "table" or type(featureAccessList[1]) ~= "table" then
		return malformedAvailability(result) -- inferred equivalent call
	end

	local access = featureAccessList[1].access
	if type(access) ~= "string" then
		return malformedAvailability(result) -- inferred equivalent call
	end

	return {
		granted = access == AccessResponseEnum.Granted,
		access = access,
	}
end

return getPioneerAccountUpgradeAvailability