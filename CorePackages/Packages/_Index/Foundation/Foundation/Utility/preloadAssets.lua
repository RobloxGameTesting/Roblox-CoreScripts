local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local Flags = require(Foundation.Utility.Flags)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local devAssert = require(Foundation.Utility.devAssert)
local Assets = FoundationCloudAssets.Assets
local preloadAsset = FoundationCloudAssets.preloadAsset

return function(value)
	if typeof(value) == "string" then value = { value } end

	Dash.forEach(value, function(key)
		local text = `preloadAssets should only be used with valid FoundationCloudAssets; {key} is an invalid name`
		if Flags.FoundationDevOnlyPropAsserts then
			devAssert(Assets[key], text)
			if not Assets[key] then
				return
			end
		else
			assert(Assets[key], text)
		end
		preloadAsset(key)
	end)
end