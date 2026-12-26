local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")

local function writeHomePageSduiPrefetchDescriptor(enabledCapabilities)
	local json = HttpService:JSONEncode({ enabledCapabilities = enabledCapabilities })

	local success, result = pcall(function()
		return AppStorageService:GetItem("HomePageSduiCapabilities")
	end)
	if success and result == json then
		return
	end

	pcall(function()
		AppStorageService:SetItem("HomePageSduiCapabilities", json)
		AppStorageService:Flush()
	end)
end

return writeHomePageSduiPrefetchDescriptor