local function getPlayersFromService(text: string?)
	local Players = game:GetService("Players")
	if not text then
		return {}
	end

	local text2 = string.lower(text)

	if string.sub(text2, 1, 1) == "@" then
		local text3 = string.sub(text2, 2)
		for _, player in Players:GetPlayers() do
			if string.lower(player.Name) == text3 then
				return {
					{
						userId = tostring(player.UserId),
						username = player.Name,
						displayName = player.DisplayName,
					},
				}
			end
		end
		return {}
	end

	local result = {}
	for _, player in Players:GetPlayers() do
		if string.lower(player.DisplayName) == text2 then
			table.insert(result, {
				userId = tostring(player.UserId),
				username = player.Name,
				displayName = player.DisplayName,
			})
		end
	end
	return result
end

return getPlayersFromService