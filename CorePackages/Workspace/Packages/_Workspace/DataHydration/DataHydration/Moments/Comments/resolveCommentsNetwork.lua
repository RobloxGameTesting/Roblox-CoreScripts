local Players = game:GetService("Players")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local SharedFlags = require(parent.SharedFlags)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)

local FFlagMomentsCommentsUseMockNetwork = SharedFlags.FFlagMomentsCommentsUseMockNetwork
local defineFastFlag = game:DefineFastFlag("MomentsCommentsMockLatency", false)
local defineFastFlag2 = game:DefineFastFlag("MomentsCommentsMockPostedViewer", false)
local commentsMockNetwork
if FFlagMomentsCommentsUseMockNetwork then
	local createCommentsMockNetwork = require(script.Parent.createCommentsMockNetwork)
	local localPlayer = Players.LocalPlayer
	commentsMockNetwork = createCommentsMockNetwork({
		fetchLatencySeconds = if defineFastFlag then 0.2 else nil,
		postLatencySeconds = if defineFastFlag then 2 else nil,
		postAuthorUserId = if defineFastFlag2 and localPlayer ~= nil and localPlayer.UserId > 0
			then tostring(localPlayer.UserId)
			else nil,
	})
end

local function resolveCommentsNetwork(p)
	if FFlagMomentsCommentsUseMockNetwork then
		return commentsMockNetwork
	end
	if p == nil then
		return nil
	end
	return p.network
end

return resolveCommentsNetwork