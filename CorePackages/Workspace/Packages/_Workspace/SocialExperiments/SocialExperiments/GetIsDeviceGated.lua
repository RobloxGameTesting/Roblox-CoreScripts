local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol

local DeviceGateFeature = require(SocialExperiments.DeviceGateFeature)

local byFeatureName = {}
local byFeatureName2 = {}

return function(data)
	if byFeatureName[data.featureName] == nil then
		byFeatureName[data.featureName] = data.enabled
	end

	if byFeatureName[data.featureName] then
		if byFeatureName2[data.featureName] == nil then
			pcall(function()
				local list = {
					SystemInfoProtocol.InfoNames.DEVICE_NAME,
					SystemInfoProtocol.InfoNames.SYSTEM_VERSION,
					SystemInfoProtocol.InfoNames.BASE_OS,
				}

				local systemInfo = SystemInfoProtocol.default:getSystemInfo(list)
				local deviceName = systemInfo.deviceName or "UnknownDeviceName"
				if typeof(deviceName) == "string" then
					for match in data.deviceNameBlackListString:gmatch("([^|]+)") do
						if deviceName:lower():find(match:lower()) then
							byFeatureName2[data.featureName] = true
							return byFeatureName2[data.featureName]
						end
					end
				end

				local baseOs = systemInfo.baseOs or "UnknownOS"
				local systemVersion = systemInfo.systemVersion or "UnknownVersion"
				if typeof(baseOs) == "string" and typeof(systemVersion) == "string" then
					local text = baseOs .. ":" .. systemVersion
					for match in data.osVersionBlackListString:gmatch("([^|]+)") do
						if text:lower():find(match:lower()) then
							byFeatureName2[data.featureName] = true
							return byFeatureName2[data.featureName]
						end
					end
				end

				byFeatureName2[data.featureName] = false
				return byFeatureName2[data.featureName]
			end)

			if byFeatureName2[data.featureName] == nil then
				byFeatureName2[data.featureName] = false
			end
		end
	else
		byFeatureName2[data.featureName] = false
	end

	return byFeatureName2[data.featureName]
end