local DsaIllegalContentReporting = script:FindFirstAncestor("DsaIllegalContentReporting")
local parent = DsaIllegalContentReporting.Parent
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local FFlagAddTakeItDownReportLinkToSurfaces = require(parent.SharedFlags).FFlagAddTakeItDownReportLinkToSurfaces

local defineFastString = game:DefineFastString("CountriesWithTakeItDownReport", "US")

local flag = false

if FFlagAddTakeItDownReportLinkToSurfaces then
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

		local parts = defineFastString:split(",")
		for _, part in ipairs(parts) do
			if countryRegion == part then
				flag = true
				return
			end
		end
	end)
end

local function getTakeItDownReportLinkVisibility()
	return FFlagAddTakeItDownReportLinkToSurfaces and flag
end

return getTakeItDownReportLinkVisibility