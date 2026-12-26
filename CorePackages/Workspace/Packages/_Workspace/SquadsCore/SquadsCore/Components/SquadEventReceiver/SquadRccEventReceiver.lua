local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local Constants = require(SquadsCore.Common.Constants)
local EventNames = require(SquadsCore.Analytics.EventNames)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local SquadRccEventManager = require(SquadsCore.ServiceManager.SquadRccEventManager)
local actOnPartyNudge = require(SquadsCore.Thunks.actOnPartyNudge)
local createConversation = require(SquadsCore.Thunks.createConversation)
local encodeUserIds = require(SquadsCore.Common.encodeUserIds)

return function(p)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local isChatEnabled = squadExternalContract.useIsChatEnabled()
	local isLoadingChatSettings = squadExternalContract.useIsLoadingChatSettings()

	React.useEffect(function()
		SquadRccEventManager:fireSquadChangeEvent(p.currentSquadId, isChatEnabled)
	end, { p.currentSquadId, isChatEnabled })

	local dispatch = useDispatch()
	local ref = React.useRef({})

	local callback = React.useCallback(function()
		for _, v in ipairs(ref.current) do
			local partySourceType = v.partySourceType
			local data = v.data
			if partySourceType == "PartyNudge" and data.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE then
				local partyAttemptId = HttpService:GenerateGUID(false)
				squadExternalContract.fireSquadAnalytics(EventNames.SquadCreateOrJoinFromRCC, {
					partySourceType = partySourceType,
					nudgeType = data.nudgeType,
					nudgeId = data.nudgeId,
					partyAttemptId = partyAttemptId,
					inviteeUserIds = encodeUserIds({ data.inviteeId }),
				})

				dispatch(createConversation({
					conversationType = "one_to_one",
					userIds = { tostring(data.inviteeId) },
					source = "createOrJoinPartyRemoteEvent",
					squadContext = squadExternalContract,
					onSuccessCallback = function(p2)
						dispatch(
							actOnPartyNudge(
								if p.currentSquadId == "" then Constants.ACCEPT_START_PARTY_REQUEST_ACTION else Constants.REJECT_START_PARTY_REQUEST_ACTION,
								data.nudgeId,
								false,
								squadExternalContract.setSquadPrompt,
								squadExternalContract.fireSquadAnalytics,
								squadExternalContract.squadLocation,
								isChatEnabled,
								partyAttemptId,
								p2
							)
						)
					end,
					onErrorCallback = function()
						dispatch(
							actOnPartyNudge(
								Constants.REJECT_START_PARTY_REQUEST_ACTION,
								data.nudgeId,
								false,
								squadExternalContract.setSquadPrompt,
								squadExternalContract.fireSquadAnalytics,
								squadExternalContract.squadLocation,
								isChatEnabled,
								partyAttemptId
							)
						)
					end,
				}))
			end
		end

		ref.current = {}
	end, {
		isChatEnabled,
		squadExternalContract,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.squadLocation,
	})

	React.useEffect(function()
		if not isLoadingChatSettings then
			if isChatEnabled then
				callback()
			else
				ref.current = {}
			end
		end

		local onClientEventConnection
		coroutine.wrap(function()
			local createOrJoinParty = RobloxReplicatedStorage:WaitForChild("CreateOrJoinParty", math.huge)
			onClientEventConnection = createOrJoinParty.OnClientEvent:Connect(
				function(partySourceType, data)
					if isLoadingChatSettings then
						table.insert(ref.current, {
							partySourceType = partySourceType,
							data = data,
						})
					elseif isChatEnabled then
						callback()
					end
				end
			)
		end)()

		return function()
			if onClientEventConnection then
				onClientEventConnection:Disconnect()
			end
		end
	end, { isLoadingChatSettings, isChatEnabled, callback })

	return nil
end