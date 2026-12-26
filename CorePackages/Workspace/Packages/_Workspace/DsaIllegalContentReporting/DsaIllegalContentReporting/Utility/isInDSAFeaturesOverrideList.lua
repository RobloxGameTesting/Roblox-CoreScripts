local Players = game:GetService("Players")

game:DefineFastString("DSAReportingAndTransparencyOverrideUserIds", "")

function isInDSAFeaturesOverrideList(p: number?): boolean
	local v = 0
	if p ~= nil then
		v = p
	else
		local localPlayer = Players.LocalPlayer
		while not localPlayer do
			Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
			localPlayer = Players.LocalPlayer
		end
		if localPlayer then
			v = localPlayer.UserId
		end
	end

	local dsaReportingAndTransparencyOverrideUserIds = game:GetFastString("DSAReportingAndTransparencyOverrideUserIds")
	for match in dsaReportingAndTransparencyOverrideUserIds:gmatch("%d+") do
		if tonumber(match) == v then
			return true
		end
	end

	return false
end

return isInDSAFeaturesOverrideList