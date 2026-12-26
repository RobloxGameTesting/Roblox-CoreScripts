local Squads = script:FindFirstAncestor("Squads")

local parent = Squads.Parent
local AppTopBanner = require(parent.AppTopBanner)

local AppTopBannerType = AppTopBanner.Enums.AppTopBannerType
local SetAppTopBanner = AppTopBanner.Actions.SetAppTopBanner
local GetAppTopBannerStore = AppTopBanner.GetAppTopBannerStore

local dependencies = require(Squads.dependencies)

local Cryo = dependencies.Cryo
local React = dependencies.React
local SharedFlags = dependencies.SharedFlags
local Hooks = require(parent.SquadsCore.Hooks)
local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadViewFlags = require(parent.SquadsCore.SquadExternalContractProvider).SquadViewFlags
local SquadRootViewType = require(parent.SquadsCore.Enums).SquadRootViewType
local encodeSquadMembers = require(parent.SquadsCore.encodeSquadMembers)
local useCurrentSquadId = Hooks.useCurrentSquadId
local useCurrentSquadMembers = Hooks.useCurrentSquadMembers
local useCurrentSquadParentChannelId = Hooks.useCurrentSquadParentChannelId
local useDispatch = dependencies.Hooks.useDispatch
local useCanAccessParty = require(Squads.Hooks.useCanAccessParty)

local FFlagEnableSquadTopBannerWideMode = SharedFlags.FFlagEnableSquadTopBannerWideMode
local FFlagUseSignalsForAppTopBanner = SharedFlags.FFlagUseSignalsForAppTopBanner

local FFlagIntroduceTopBannerPartyStates = require(Squads.Flags.FFlagIntroduceTopBannerPartyStates)

local defineFastFlag = game:DefineFastFlag("FixSquadTopBannerMemo", false)

return function()
	local dispatch = useDispatch()

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local squadId = useCurrentSquadId()
	local currentSquadParentChannelId = useCurrentSquadParentChannelId()
	local currentSquadMembers = if FFlagIntroduceTopBannerPartyStates then useCurrentSquadMembers() else nil

	local squadMemberList = if defineFastFlag then React.useMemo(function()
			if FFlagIntroduceTopBannerPartyStates and currentSquadMembers then
				return (Cryo.List.map(currentSquadMembers, function(currentSquadMember)
					return currentSquadMember.userId
				end))
			end
			return {}
		end, { if FFlagIntroduceTopBannerPartyStates then currentSquadMembers else nil })
		elseif FFlagIntroduceTopBannerPartyStates and currentSquadMembers
		then Cryo.List.map(currentSquadMembers, function(currentSquadMember)
			return currentSquadMember.userId
		end)
		else {}

	local ref = if FFlagIntroduceTopBannerPartyStates then React.useRef(os.clock()) else nil

	local callback = React.useCallback(function()
		if squadExternalContract.navigateIntoSquadLobby and currentSquadParentChannelId then
			dispatch(
				squadExternalContract.navigateIntoSquadLobby({ conversationId = currentSquadParentChannelId }, true)
			)
		end

		if FFlagIntroduceTopBannerPartyStates then
			local squadMembers = encodeSquadMembers(currentSquadMembers)
			squadExternalContract.fireSquadAnalytics(EventNames.SquadTopBannerClicked, {
				squadId = squadId,
				parentChannelId = currentSquadParentChannelId,
				squadMembers = squadMembers,
				timePassedSinceLastStateUpdatedInSec = os.clock() - ref.current,
			})
		end
	end, {
		if FFlagIntroduceTopBannerPartyStates then squadId else nil,
		currentSquadParentChannelId,
		dispatch,
		squadExternalContract.navigateIntoSquadLobby,
		if FFlagIntroduceTopBannerPartyStates then squadExternalContract.fireSquadAnalytics else nil,
		if FFlagIntroduceTopBannerPartyStates then currentSquadMembers else nil,
	})

	local getConversationFromId = squadExternalContract.useGetConversationFromId(currentSquadParentChannelId)
	local parentChannelType = getConversationFromId and getConversationFromId.type
	local participants = getConversationFromId and getConversationFromId.participants

	local canAccessParty = useCanAccessParty()

	local squadRootView = squadExternalContract.useSquadRootView()
	if FFlagEnableSquadTopBannerWideMode then
		local squadTopBannerDisabled = squadExternalContract.useSquadTopBannerDisabled()
		React.useEffect(function()
			local v = squadId and (not squadTopBannerDisabled or squadRootView == SquadRootViewType.None)

			if canAccessParty and v then
				if FFlagIntroduceTopBannerPartyStates then
					ref.current = os.clock()
				end

				if FFlagUseSignalsForAppTopBanner then
					GetAppTopBannerStore(false).setAppTopBanner(
						true,
						AppTopBannerType.ActiveSquad,
						if FFlagIntroduceTopBannerPartyStates then {
							squadMemberList = squadMemberList,
							parentChannelType = parentChannelType,
							parentChannelParticipants = participants,
						} else nil,
						callback
					)
				else
					dispatch(SetAppTopBanner(
						true,
						AppTopBannerType.ActiveSquad,
						if FFlagIntroduceTopBannerPartyStates then {
							squadMemberList = squadMemberList,
							parentChannelType = parentChannelType,
							parentChannelParticipants = participants,
						} else nil,
						callback
					))
				end
			elseif FFlagUseSignalsForAppTopBanner then
				GetAppTopBannerStore(false).setAppTopBanner(false, AppTopBannerType.None, nil)
			else
				dispatch(SetAppTopBanner(false, AppTopBannerType.None, nil))
			end
		end, {
			squadId,
			if FFlagIntroduceTopBannerPartyStates then squadMemberList else nil,
			dispatch,
			callback,
			parentChannelType,
			participants,
			squadTopBannerDisabled,
			squadRootView,
		})
	else
		local squadViewFlags = squadExternalContract.useSquadViewFlags()
		React.useEffect(function()
			local v = squadId
				and (
					bit32.band(squadViewFlags, SquadViewFlags.SquadLobby) == 0
					or squadRootView == SquadRootViewType.None
				)

			if canAccessParty and v then
				if FFlagIntroduceTopBannerPartyStates then
					ref.current = os.clock()
				end

				if FFlagUseSignalsForAppTopBanner then
					GetAppTopBannerStore(false).setAppTopBanner(
						true,
						AppTopBannerType.ActiveSquad,
						if FFlagIntroduceTopBannerPartyStates then {
							squadMemberList = squadMemberList,
							parentChannelType = parentChannelType,
							parentChannelParticipants = participants,
						} else nil,
						callback
					)
				else
					dispatch(SetAppTopBanner(
						true,
						AppTopBannerType.ActiveSquad,
						if FFlagIntroduceTopBannerPartyStates then {
							squadMemberList = squadMemberList,
							parentChannelType = parentChannelType,
							parentChannelParticipants = participants,
						} else nil,
						callback
					))
				end
			elseif FFlagUseSignalsForAppTopBanner then
				GetAppTopBannerStore(false).setAppTopBanner(false, AppTopBannerType.None, nil)
			else
				dispatch(SetAppTopBanner(false, AppTopBannerType.None, nil))
			end
		end, {
			squadId,
			if FFlagIntroduceTopBannerPartyStates then squadMemberList else nil,
			dispatch,
			callback,
			squadViewFlags,
			parentChannelType,
			participants,
			squadRootView,
		})
	end

	return nil
end