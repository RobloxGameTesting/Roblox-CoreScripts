local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")

local function writeHomePageSduiPrefetchClientCapabilities(object)
	local json = HttpService:JSONEncode({ clientCapabilities = object:jsonEncode() })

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

return writeHomePageSduiPrefetchClientCapabilities