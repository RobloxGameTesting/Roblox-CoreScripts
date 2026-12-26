local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local defineFastFlag = game:DefineFastFlag("EnableGenericIllegalContentReporting3", false)
local defineFastString = game:DefineFastString(
	"CountriesWithGenericIllegalContentReporting2",
	"AT,BE,BG,CY,CZ,DE,DK,EE,ES,FI,FR,GR,HR,HU,IE,IT,LT,LU,LV,MT,NL,PL,PT,RO,SE,SI,SK,GB,AU"
)

local flag = false

if defineFastFlag then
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

local function isShowGenericIllegalContentReportingLink()
	return defineFastFlag and flag
end

return isShowGenericIllegalContentReportingLink