local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities

local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentsIxpEnabled = SharedFlags.FFlagMomentsCommentsIxpEnabled

local v = table.freeze({
	canRead = true,
	canWrite = true,
	canReact = true,
})

local function useGuacCommentCapabilities()
	local momentsCapabilities = GetMomentsCapabilities(false)
	local canRead = SignalsReact.useSignalState(momentsCapabilities.getCanReadComments)
	local canWrite = SignalsReact.useSignalState(momentsCapabilities.getCanWriteComments)
	local canReact = SignalsReact.useSignalState(momentsCapabilities.getCanReactToComments)
	return { canRead = canRead, canWrite = canWrite, canReact = canReact }
end

local function useAllowedCommentCapabilities()
	return v
end

if FFlagMomentsComments or FFlagMomentsCommentsIxpEnabled then
	return useGuacCommentCapabilities
end

return useAllowedCommentCapabilities