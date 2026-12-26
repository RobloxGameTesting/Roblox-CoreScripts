local Players = game:GetService("Players")

local function computeImpactedUserCount(p, userId: string)
	if not p or not p.participants then
		return 0
	end
	local player = Players:GetPlayerByUserId(tonumber(userId))
	if not player or not player.Character or not player.Character.PrimaryPart then
		return 0
	end
	local position = player.Character.PrimaryPart.Position
	local count = 0
	for k in pairs(p.participants) do
		local userId2 = tonumber(k)
		if userId2 and userId2 ~= player.UserId then
			local player2 = Players:GetPlayerByUserId(userId2)
			if
				player2
				and player2.Character
				and player2.Character.PrimaryPart
				and (player2.Character.PrimaryPart.Position - position).Magnitude <= 160
			then
				count += 1
			end
		end
	end

	return count
end

return computeImpactedUserCount