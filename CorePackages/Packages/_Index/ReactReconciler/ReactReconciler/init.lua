-- 2 of 2 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local ReactInternalTypes = require(script.ReactInternalTypes)
local ReactRootTags = require(script.ReactRootTags)

local ReactFiberHostConfigModule = require(script.ReactFiberHostConfig)

local ReactFiberHotReloading = require(script["ReactFiberHotReloading.new"])

local function initialize(config)
	local ReactFiberHostConfig = require(script.ReactFiberHostConfig)
	for name, implementation in config do
		ReactFiberHostConfig[name] = implementation
	end

	return require(script.ReactFiberReconciler)
end

return initialize