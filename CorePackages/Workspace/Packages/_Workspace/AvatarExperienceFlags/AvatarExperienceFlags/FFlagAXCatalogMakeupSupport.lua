local success = pcall(function()
	return Enum.AvatarAssetType.EyeMakeup
end)

return success and game:DefineFastFlag("AXCatalogMakeupSupport10", false)