local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local AddSystemInfoToArgs = require(parent.DiscoveryUtils).AddSystemInfoToArgs

local keys = {
	cpuCores = "cpucore",
	deviceManufacturer = "manufacturer",
	if64Bit = "if_64bit",
	maxMemory = "deviceram",
	systemVersion = "osversion",
	networkType = "networktype",
	cpuMake = "cpu_make",
	cpuSpeed = "cpu_speed",
	GPU = "gpu_adapter",
	availRAM = "avail_ram",
}

local function buildHomeSystemContextFeatures()
	local dict = {}
	AddSystemInfoToArgs(dict)

	local texts = {}

	for k, key in keys do
		local entry = dict[k]
		if entry ~= nil and entry ~= "" then
			texts[key] = tostring(entry)
		end
	end

	local maxResolution = dict.maxResolution
	if typeof(maxResolution) == "string" then
		local screenwidth, screenheight = string.match(maxResolution, "^(%d+)x(%d+)$")
		if screenwidth and screenheight then
			texts.screenwidth = screenwidth
			texts.screenheight = screenheight
		end
	end

	return texts
end

return buildHomeSystemContextFeatures