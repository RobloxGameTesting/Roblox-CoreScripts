local Players = game:GetService("Players")

local function getOtherDisplayNameInWhisperChannel(instance, player)
	for _, textSource in ipairs(instance:GetChildren()) do
		if textSource:IsA("TextSource") then
			local userId = textSource.UserId
			local player2 = Players:GetPlayerByUserId(userId)
			if player2 and player2 ~= player then
				return player2.DisplayName
			end
		end
	end

	return nil
end

return getOtherDisplayNameInWhisperChannel