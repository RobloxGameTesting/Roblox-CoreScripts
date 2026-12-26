local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetMomentDetailsStore = require(AppChat.Stores.GetMomentDetailsStore)
local MomentDetailsStatus = require(script.Parent.MomentDetailsStatus)

local FFlagAppChatMomentShareCardEdgeCases = require(AppChat.Flags.FFlagAppChatMomentShareCardEdgeCases)

local MomentStatus = MomentsTypes.Enums.MomentStatus

local v = { metadata = {} }

local function useMomentDetails(p: string, p2)
	local momentDetailsStore = GetMomentDetailsStore(false)
	local fetchMomentDetails = React.useMemo(function()
		return momentDetailsStore.getAndFetchMomentDetails(p, p2)
	end, { momentDetailsStore, p, p2 })
	local signalState = SignalsReact.useSignalState(fetchMomentDetails.data)
	local signalState2 = SignalsReact.useSignalState(fetchMomentDetails.status)
	local v2 = signalState or v
	local metadata = v2.metadata
	local creatorId = v2.creatorId
	local description = metadata.description
	local universeId = metadata.universeId
	local experienceName = metadata.experienceName
	local likeCount = metadata.likeCount
	local assetId = v2.assetId
	local captureType = metadata.captureType
	local assetAccessContext = metadata.assetAccessContext
	local isModerated = v2.isModerated
	local status = v2.status

	return React.useMemo(
		function()
			if signalState == nil then
				if signalState2 == DataHydration.DataStatus.Failed then
					return { status = MomentDetailsStatus.Error }
				end
				return { status = MomentDetailsStatus.Loading }
			end

			if FFlagAppChatMomentShareCardEdgeCases and (isModerated == true or status == MomentStatus.Deleted) then
				return { status = MomentDetailsStatus.Unavailable }
			end

			return {
				status = MomentDetailsStatus.Ready,
				creatorId = creatorId,
				description = description,
				universeId = universeId,
				experienceName = experienceName,
				likeCount = likeCount,
				assetId = assetId,
				captureType = captureType,
				assetAccessContext = assetAccessContext,
			}
		end,
		{
			signalState2,
			signalState ~= nil,
			creatorId,
			description,
			universeId,
			experienceName,
			likeCount,
			assetId,
			captureType,
			assetAccessContext,
			isModerated,
			status,
		}
	)
end

return useMomentDetails