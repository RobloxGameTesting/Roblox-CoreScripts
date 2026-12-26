local parent = script.Parent
local ConsolidatedAssets = require(parent.Generated.ConsolidatedAssets)
local ContentProvider = game:GetService("ContentProvider")

local function preloadAsset(key: string)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Image = ConsolidatedAssets[key].assetId

	task.spawn(function()
		ContentProvider:PreloadAsync({ imageLabel })
		imageLabel:Destroy()
	end)
end

return preloadAsset