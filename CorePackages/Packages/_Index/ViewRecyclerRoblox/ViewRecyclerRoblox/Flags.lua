local fFlagViewRecyclerReact08 = game:DefineFastFlag("ViewRecyclerReact08", false)
local defineFastFlag = game:DefineFastFlag("ViewRecyclerReact084", false)
local defineFastFlag2 = game:DefineFastFlag("ViewRecyclerReact085", false)

return table.freeze({
	FFlagViewRecyclerReact08 = fFlagViewRecyclerReact08,
	FFlagViewRecyclerReact084 = fFlagViewRecyclerReact08 and defineFastFlag,
	FFlagViewRecyclerReact085 = fFlagViewRecyclerReact08 and defineFastFlag and defineFastFlag2,
})