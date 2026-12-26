local Players = game:GetService("Players")

game:DefineFastString("SelectInSceneReportMenuOverrideUserIds", "")

function isInSelectInSceneReportMenuOverrideList(): boolean
	local localPlayer = Players.LocalPlayer
	while not localPlayer do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		localPlayer = Players.LocalPlayer
	end

	local selectInSceneReportMenuOverrideUserIds = game:GetFastString("SelectInSceneReportMenuOverrideUserIds")
	for match in selectInSceneReportMenuOverrideUserIds:gmatch("%d+") do
		if localPlayer and tonumber(match) == localPlayer.UserId then
			return true
		end
	end

	return false
end

return isInSelectInSceneReportMenuOverrideList