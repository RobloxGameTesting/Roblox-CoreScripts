local function resolveDisplayName(player)
	if player.DisplayName ~= nil and player.DisplayName ~= "" then
		return player.DisplayName
	end
	return player.Name
end

return resolveDisplayName