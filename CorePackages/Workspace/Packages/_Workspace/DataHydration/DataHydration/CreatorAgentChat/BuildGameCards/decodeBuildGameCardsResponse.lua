local function decodeChips(chipsUsedForGeneration)
	local chips = {}
	if typeof(chipsUsedForGeneration) ~= "table" then
		return chips
	end
	for _, chip in chipsUsedForGeneration do
		if typeof(chip) == "string" and chip ~= "" then
			table.insert(chips, chip)
		end
	end
	return chips
end

local function decodeCard(gameCard)
	if typeof(gameCard) ~= "table" then
		return nil
	end

	local template = gameCard.template
	local variant = gameCard.variant
	local prompt = gameCard.prompt
	local videoAssetId = gameCard.videoAssetId

	if
		typeof(template) ~= "string"
		or template == ""
		or typeof(variant) ~= "string"
		or variant == ""
		or typeof(prompt) ~= "string"
		or videoAssetId ~= nil and typeof(videoAssetId) ~= "number"
	then
		return nil
	end
	return {
		template = template,
		variant = variant,
		prompt = prompt,
		chipsUsedForGeneration = decodeChips(gameCard.chipsUsedForGeneration),
		videoAssetId = videoAssetId,
	}
end

local function decodeBuildGameCardsResponse(data)
	if typeof(data) ~= "table" then
		error("build game cards response is not an object")
	end

	local gameCards = data.gameCards
	if typeof(gameCards) ~= "table" then
		error("build game cards response is missing gameCards")
	end
	local seed = data.seed
	if typeof(seed) ~= "string" or seed == "" then
		error("build game cards response is missing seed")
	end

	local gameCards2 = {}
	for _, gameCard in gameCards do
		local card = decodeCard(gameCard)
		if card ~= nil then
			table.insert(gameCards2, card)
		end
	end

	local cursor = if typeof(data.cursor) == "string" and data.cursor ~= "" then data.cursor else nil
	return {
		gameCards = gameCards2,
		seed = seed,
		cursor = cursor,
	}
end

return decodeBuildGameCardsResponse