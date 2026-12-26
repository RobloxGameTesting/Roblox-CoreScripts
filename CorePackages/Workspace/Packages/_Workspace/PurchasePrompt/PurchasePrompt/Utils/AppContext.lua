local AppContext = {}

AppContext.Enum = {
	IN_APP = "IN_APP",
	IN_EXPERIENCE = "IN_EXPERIENCE",
}

function AppContext.get(): string
	return game.GameId == 0 and "IN_APP" or "IN_EXPERIENCE"
end

return AppContext