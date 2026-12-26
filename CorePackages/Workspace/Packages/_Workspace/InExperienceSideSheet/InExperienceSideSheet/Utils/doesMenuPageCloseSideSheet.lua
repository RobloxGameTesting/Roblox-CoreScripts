local set = {
	ExitModalPage = true,
	LeaveGamePage = true,
	LeaveGameToHomePage = true,
	LeaveGameUpsellPage = true,
	ResetCharacter = true,
}

return function(key: string?): boolean
	return key ~= nil and set[key] == true
end