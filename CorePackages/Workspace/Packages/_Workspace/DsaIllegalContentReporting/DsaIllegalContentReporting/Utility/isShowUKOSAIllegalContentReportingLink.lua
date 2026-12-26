local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local flag = false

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

	if countryRegion == "GB" then
		flag = true
	end
end)

local function isShowUKOSAIllegalContentReportingLink()
	return flag
end

return isShowUKOSAIllegalContentReportingLink