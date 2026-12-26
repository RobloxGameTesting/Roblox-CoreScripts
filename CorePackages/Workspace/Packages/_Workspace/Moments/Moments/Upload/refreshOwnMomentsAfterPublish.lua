local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)

local function findByAssetId(moments, assetId: number) -- 1 equivalent call inferred from this helper
	if moments == nil then
		return nil
	end
	for _, moment in moments do
		if moment.assetId == assetId then
			return moment
		end
	end
	return nil
end

local function refreshOwnMomentsAfterPublish(assetId: number, options)
	local options2 = options or {}
	local userStore = if options2.userStore ~= nil then options2.userStore else MomentsGetMomentsUserStore(false)

	local wait = options2.wait or function(duration: number)
		task.wait(duration)
	end

	local userId

	if options2.getLocalUserId ~= nil then
		userId = options2.getLocalUserId()
	else
		local localPlayer = Players.LocalPlayer
		userId = if localPlayer ~= nil then localPlayer.UserId else nil
	end
	if userId == nil then
		return nil
	end

	for i = 1, 6 do
		if i > 1 then
			wait(2)
		end

		userStore.invalidateUser(userId)

		local success, result = userStore.getUserMoments(userId, nil):await()
		if success then
			local moment = findByAssetId(result.moments, assetId) -- inferred equivalent call
			if moment ~= nil then
				return moment
			end
		end
	end

	return nil
end

return refreshOwnMomentsAfterPublish