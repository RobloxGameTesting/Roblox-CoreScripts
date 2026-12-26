local function sizeString(p: number): string
	return string.format("%dx%d", p, p)
end

return {
	FIntGameIconSmallSizePx = game:DefineFastInt("LuaAppGameIconSmallSizePx", 150),

	FIntGameIconLargeSizePx = game:DefineFastInt("LuaAppGameIconLargeSizePx", 512),

	sizeString = sizeString,
}