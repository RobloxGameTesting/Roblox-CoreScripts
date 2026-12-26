local parent = script:FindFirstAncestor("ShareSheet").Parent

return game:DefineFastFlag("ShareSheetDesktopReadiness3", false)
	and require(parent.SharedFlags).FFlagAppCompositionContainerWidth
	and require(script.Parent.FFlagShareSheetOmitsEmptyActions)