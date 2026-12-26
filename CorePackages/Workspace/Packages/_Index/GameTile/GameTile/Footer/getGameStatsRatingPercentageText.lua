local function getGameStatsRatingPercentageText(p: number?, p2: number?)
	local gameStatsRatingPercentageText = "--"

	if p == nil or p < 0 then
		p = 0
	end

	if p2 == nil or p2 < 0 then
		p2 = 0
	end

	local sum = p + p2

	if sum > 0 then
		gameStatsRatingPercentageText = tostring(math.floor(p / sum * 100))
	end

	return gameStatsRatingPercentageText
end

return getGameStatsRatingPercentageText