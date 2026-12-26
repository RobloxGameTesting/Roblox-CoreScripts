local function getUniverseId(): string?
	return if game.GameId > 0 then tostring(game.GameId) else nil
end

return getUniverseId