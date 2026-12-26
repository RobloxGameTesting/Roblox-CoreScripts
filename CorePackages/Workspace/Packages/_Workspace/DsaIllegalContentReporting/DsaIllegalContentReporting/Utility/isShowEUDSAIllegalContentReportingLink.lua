local DsaIllegalContentReporting = script:FindFirstAncestor("DsaIllegalContentReporting")
local parent = DsaIllegalContentReporting.Parent
local Constants = require(DsaIllegalContentReporting.Utility.Constants)
local SharedFlags = require(parent.SharedFlags)

local isInDSAFeaturesOverrideList = require(DsaIllegalContentReporting.Utility.isInDSAFeaturesOverrideList)
local GetFFlagDSAIllegalContentReporting = SharedFlags.GetFFlagDSAIllegalContentReporting

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local flag = false

if GetFFlagDSAIllegalContentReporting() then
	task.spawn(function()
		local localPlayer = Players.LocalPlayer
		while not localPlayer do
			Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
			localPlayer = Players.LocalPlayer
		end

		local success, countryRegion = pcall(
			LocalizationService.GetCountryRegionForPlayerAsync,
			LocalizationService,
			localPlayer
		)

		if not success then
			return
		end

		for _, eligibleCountryRegionCode in ipairs(Constants.ELIGIBLE_COUNTRY_REGION_CODES) do
			if countryRegion == eligibleCountryRegionCode then
				flag = true
				return
			end
		end
	end)
end

function isShowEUDSAIllegalContentReportingLink()
	if isInDSAFeaturesOverrideList() then
		return true
	end
	return GetFFlagDSAIllegalContentReporting() and flag
end

return isShowEUDSAIllegalContentReportingLink