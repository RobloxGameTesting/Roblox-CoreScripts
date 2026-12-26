local Parsing = {}

Parsing.CODE_BLOCK_INDENT = 4

function Parsing.columnsToNextTabStop(x: number): number
	return 4 - x % 4
end

return Parsing