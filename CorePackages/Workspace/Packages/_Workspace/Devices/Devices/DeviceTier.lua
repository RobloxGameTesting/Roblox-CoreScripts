local defineFastInt = game:DefineFastInt("ReactLowEndMemoryCutoff", 3500)
local defineFastInt2 = game:DefineFastInt("ReactHighEndMemoryCutoff", 7500)

local Devices = script:FindFirstAncestor("Devices")
local parent = Devices.Parent
local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol

local _ = {
	LowEnd = "LowEnd",
	MidTier = "MidTier",
	HighEnd = "HighEnd",
}

local DeviceTier = {}

function DeviceTier.GetDeviceMemoryTier(): string?
	local success, result = pcall(function()
		return SystemInfoProtocol.default:getSystemInfo({ SystemInfoProtocol.InfoNames.MAX_MEMORY })
	end)
	if success and typeof(result) == "table" then
		local number = tonumber(result[SystemInfoProtocol.InfoNames.MAX_MEMORY])
		if not number then
			return nil
		end

		if number <= defineFastInt then
			return "LowEnd"
		elseif number >= defineFastInt2 then
			return "HighEnd"
		end
		return "MidTier"
	end

	return nil
end

return DeviceTier