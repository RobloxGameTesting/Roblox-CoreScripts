local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent
local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol
local FFlagTestDeviceForFAEUpsell = require(script.Parent.FFlagTestDeviceForFAEUpsell)
local defineFastString = game:DefineFastString("FAEUpsellDeviceNamePipeDenyList", "")
local defineFastString2 = game:DefineFastString("FAEUpsellSystemVersionPipeDenyList", "")

local v
local function deviceMeetsRequirementsForFAE()
	if not FFlagTestDeviceForFAEUpsell then
		return true
	end
	if v ~= nil then
		return v
	end
	local success, result = pcall(function()
		local list = {
			SystemInfoProtocol.InfoNames.DEVICE_NAME,
			SystemInfoProtocol.InfoNames.SYSTEM_VERSION,
			SystemInfoProtocol.InfoNames.BASE_OS,
		}

		local systemInfo = SystemInfoProtocol.default:getSystemInfo(list)
		local deviceName = systemInfo.deviceName or "Unknown"

		if typeof(deviceName) == "string" then
			for match in defineFastString:gmatch("([^|]+)") do
				if deviceName:lower():find(match:lower()) then
					v = false
					return v
				end
			end
		end

		local baseOs = systemInfo.baseOs or "UnknownOS"
		local systemVersion = systemInfo.systemVersion or "UnknownVersion"
		local text = baseOs .. ":" .. systemVersion

		if typeof(text) == "string" then
			for match in defineFastString2:gmatch("([^|]+)") do
				if text:lower():find(match:lower()) then
					v = false
					return v
				end
			end
		end
		v = true
		return v
	end)
	if success then
		return result
	end
	return true
end

return deviceMeetsRequirementsForFAE