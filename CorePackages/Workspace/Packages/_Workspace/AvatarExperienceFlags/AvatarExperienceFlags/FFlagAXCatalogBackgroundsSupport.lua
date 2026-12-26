local FFlagAXBackgroundsRoot = require(script.Parent.FFlagAXBackgroundsRoot)

local success = pcall(function()
	return Enum.AvatarAssetType.AvatarBackground
end)

return game:DefineFastFlag("AXCatalogBackgroundsSupport", false) and FFlagAXBackgroundsRoot and success