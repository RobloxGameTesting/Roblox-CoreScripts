local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Assets = require(parent.FoundationCloudAssets).Assets

return function(key: string): boolean
	return Assets[key] ~= nil
end