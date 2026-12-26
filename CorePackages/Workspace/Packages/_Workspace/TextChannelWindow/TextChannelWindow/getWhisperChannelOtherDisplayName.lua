local Players = game:GetService("Players")

local function getWhisperChannelOtherDisplayName(instance, p: string)
	for _, textSource in instance:GetChildren() do
		if textSource:IsA("TextSource") and tostring(textSource.UserId) ~= p then
			local player = Players:GetPlayerByUserId(textSource.UserId)
			if player then
				return player.DisplayName
			end
		end
	end

	return nil
end

return getWhisperChannelOtherDisplayName