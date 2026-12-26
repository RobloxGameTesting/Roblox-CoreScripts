local Players = game:GetService("Players")

local function getPlayerFromPart(instance)
	if not instance then
		return nil
	end

	for _, player in pairs(Players:GetPlayers()) do
		local character = player.Character
		if character and instance:IsDescendantOf(character) then
			return player
		end
	end

	return nil
end

return getPlayerFromPart