local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol

local FStringLuaAppEdpAudioManufacturerDenyList = require(parent.SharedFlags).FStringLuaAppEdpAudioManufacturerDenyList

local v

local function isAudioPlaybackAllowedForDevice()
	if v ~= nil then
		return v
	end

	v = true

	pcall(function()
		local systemInfo = SystemInfoProtocol.default:getSystemInfo({ SystemInfoProtocol.InfoNames.MANUFACTURER })
		if typeof(systemInfo.manufacturer) == "string" then
			for text in FStringLuaAppEdpAudioManufacturerDenyList:gmatch("(%w+)") do
				if typeof(text) == "string" and string.lower(text) == string.lower(systemInfo.manufacturer) then
					v = false
				end
			end
		end
	end)

	return v
end

return isAudioPlaybackAllowedForDevice