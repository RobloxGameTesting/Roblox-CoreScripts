local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local AmpUpsell = require(parent.AmpUpsell)
local AmpApiProvider = AmpUpsell.AmpApiProvider
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum

local MarketingConsentOptInMethod = require(AccountUpgrade.MarketingConsentOptInMethod)
local FStringAccountUpgradeAmpNameSpace = require(AccountUpgrade.Flags.FStringAccountUpgradeAmpNameSpace)

local FStringAccountUpgradeMarketingConsentAmpFeatureName = require(AccountUpgrade.Flags.FStringAccountUpgradeMarketingConsentAmpFeatureName)

local FStringAccountUpgradeMarketingConsentGateAmpFeatureName = require(AccountUpgrade.Flags.FStringAccountUpgradeMarketingConsentGateAmpFeatureName)

local FStringDebugAccountUpgradeMarketingConsentOverride = require(AccountUpgrade.Flags.FStringDebugAccountUpgradeMarketingConsentOverride)

local function getMarketingConsentOptInMethod()
	if FStringDebugAccountUpgradeMarketingConsentOverride == "AutoOptIn" then
		return MarketingConsentOptInMethod.AutoOptIn
	elseif FStringDebugAccountUpgradeMarketingConsentOverride == "Checkbox" then
		return MarketingConsentOptInMethod.Checkbox
	end

	local FStringAccountUpgradeMarketingConsentGateAmpFeatureName2 = FStringAccountUpgradeMarketingConsentGateAmpFeatureName
	local FStringAccountUpgradeMarketingConsentAmpFeatureName2 = FStringAccountUpgradeMarketingConsentAmpFeatureName
	if
		FStringAccountUpgradeMarketingConsentGateAmpFeatureName2 == ""
		or FStringAccountUpgradeMarketingConsentAmpFeatureName2 == ""
	then
		return MarketingConsentOptInMethod.None
	end

	local success, result = pcall(function()
		return AmpApiProvider.getFeatureAccess(
			{
				FStringAccountUpgradeMarketingConsentGateAmpFeatureName2,
				FStringAccountUpgradeMarketingConsentAmpFeatureName2,
			},
			FStringAccountUpgradeAmpNameSpace
		)
	end)
	if not success or type(result) ~= "table" or type(result.featureAccessList) ~= "table" then
		return MarketingConsentOptInMethod.None
	end

	local accessesByFeature = {}
	for _, featureAccess in result.featureAccessList do
		if type(featureAccess) == "table" and type(featureAccess.feature) == "string" then
			accessesByFeature[featureAccess.feature] = featureAccess.access
		end
	end

	if accessesByFeature[FStringAccountUpgradeMarketingConsentGateAmpFeatureName2] ~= AccessResponseEnum.Granted then
		return MarketingConsentOptInMethod.None
	end

	local access = accessesByFeature[FStringAccountUpgradeMarketingConsentAmpFeatureName2]
	if access == AccessResponseEnum.Granted then
		return MarketingConsentOptInMethod.AutoOptIn
	elseif access == AccessResponseEnum.Denied then
		return MarketingConsentOptInMethod.Checkbox
	end
	return MarketingConsentOptInMethod.None
end

return getMarketingConsentOptInMethod