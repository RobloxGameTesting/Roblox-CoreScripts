local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local playtestTeleportRemote = require(script.Parent.playtestTeleportRemote)

local currentChild

local function getRemote() -- 1 equivalent call inferred from this helper
	if currentChild ~= nil then
		return currentChild
	end

	local child = RobloxReplicatedStorage:WaitForChild(playtestTeleportRemote.REMOTE_NAME, math.huge)
	currentChild = child
	return child
end

local function teleportToPlace(p: number)
	getRemote():FireServer(p) -- inferred equivalent call
end

return teleportToPlace