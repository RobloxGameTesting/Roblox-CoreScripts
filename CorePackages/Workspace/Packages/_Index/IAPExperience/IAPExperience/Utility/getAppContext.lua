local function getAppContext(): string
	return game.GameId == 0 and "UA" or "IN_EXPERIENCE"
end

return getAppContext