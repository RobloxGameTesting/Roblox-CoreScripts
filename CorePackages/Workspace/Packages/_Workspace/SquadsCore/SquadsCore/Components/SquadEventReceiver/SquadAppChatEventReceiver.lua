local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Constants = require(SquadsCore.Common.Constants)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local useCurrentSquadParentChannelId = require(SquadsCore.Hooks.useCurrentSquadParentChannelId)

local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local SharedFlags = require(parent.SharedFlags)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local FFlagSquadAppChatRTNFix = SharedFlags.FFlagSquadAppChatRTNFix

local function SquadAppChatEventReceiver(p)
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local id = if FFlagSquadAppChatRTNFix then useCurrentSquadParentChannelId() else p.conversationId

	RealtimeDelivery.useRealtimeNamespace(Constants.COMMUNICATION_CHANNEL_RTN_NAMESPACE, function(data)
		local v = not FFlagSquadAppChatRTNFix and p.conversationId and p.conversationId == data.ChannelId
		if data.ChannelType == Constants.SQUAD_CHANNEL_TYPE then
			if FFlagSquadAppChatRTNFix then
				v = id and id == data.ParentChannelId
			end

			if
				data.Type == Constants.CHANNEL_CREATED_DETAIL_TYPE and not v
				or data.Type == Constants.CHANNEL_DELETED_DETAIL_TYPE
			then
				squadExternalContract.fetchParentChannelDetails(dispatch, data.ParentChannelId)
			end

			if
				data.Type == Constants.CHANNEL_UPDATED_DETAIL_TYPE
				and data.PreviousChannelStatus
				and data.PreviousChannelStatus.ParentChannelId
			then
				squadExternalContract.fetchParentChannelDetails(
					dispatch,
					data.PreviousChannelStatus.ParentChannelId
				)
			end
		end
	end, { dispatch, id, squadExternalContract.fetchParentChannelDetails })

	return nil
end

return SquadAppChatEventReceiver