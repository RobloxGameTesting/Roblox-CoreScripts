local function identity(data): string
	local text = if data.rank > 0 then `rank:{data.rank}` else `cell:{data.cell}`
	return `{text}/{data.universeId}/{data.adFlag}/{data.adId}`
end

return { identity = identity }