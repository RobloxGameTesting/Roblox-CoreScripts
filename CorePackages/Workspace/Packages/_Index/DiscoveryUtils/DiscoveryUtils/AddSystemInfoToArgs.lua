local parent = script:FindFirstAncestor("DiscoveryUtils").Parent
local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol
local ArgCheck = require(parent.ArgCheck)

local dict = {
	[SystemInfoProtocol.InfoNames.MANUFACTURER] = "deviceManufacturer",
	[SystemInfoProtocol.InfoNames.BASE_OS] = "operatingSystemVersion",
	[SystemInfoProtocol.InfoNames.IS_64BIT] = "if64Bit",
	[SystemInfoProtocol.InfoNames.CPU_CORE_COUNT] = "cpuCores",
}

local function AddSystemInfoToArgs(dict2, p)
	local v = p or SystemInfoProtocol.ALL_INFO_NAMES

	local success, result = pcall(function()
		return SystemInfoProtocol.default:getSystemInfo(v)
	end)
	if success and typeof(result) == "table" then
		for k, v2 in pairs(result) do
			local v3 = dict[k] or k
			ArgCheck.assert(
				dict2[v3] == nil,
				"Field '" .. tostring(v3) .. "' already exists in argument table!  Will be overwritten."
			)
			dict2[v3] = v2
		end
	end
end

return AddSystemInfoToArgs