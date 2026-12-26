local fFlagViewRecyclerReact08 = game:DefineFastFlag("ViewRecyclerReact08", false)
local defineFastFlag = game:DefineFastFlag("ViewRecyclerReact084", false)

return table.freeze({
	FFlagViewRecyclerReact08 = fFlagViewRecyclerReact08,
	FFlagViewRecyclerReact084 = fFlagViewRecyclerReact08 and defineFastFlag,
})