local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local dependencies = require(Squads.dependencies)

local React = dependencies.React
local SharedFlags = dependencies.SharedFlags
local isPresenceJoinable = require(Squads.Common.isPresenceJoinable)
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local Constants = require(parent.SquadsCore.Constants)
local Hooks = require(parent.SquadsCore.Hooks)

local useIsLocalPlayerPartyVoiceEligible = Hooks.useIsLocalPlayerPartyVoiceEligible
local useIsUserPartyVoiceEligible = Hooks.useIsUserPartyVoiceEligible
local useIsCurrentSquadPartyVoiceEligible = Hooks.useIsCurrentSquadPartyVoiceEligible
local useBackgroundExperience = CrossExperienceVoice.Hooks.useBackgroundExperience
local useCurrentSquadParentChannelId = Hooks.useCurrentSquadParentChannelId

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice

local function useSquadUserDropdownMenuButtons(p, flag: boolean)
	local localUserId = useLocalUserId()
	local flag2 = tostring(localUserId) == tostring(p)

	local voiceChannelId
	local voiceIneligibleButton = false
	local muteVoiceButton = false

	if GetFFlagEnableCrossExpVoice() then
		local v = if p then tonumber(p) else nil

		local backgroundExperience = useBackgroundExperience()
		voiceChannelId = React.useMemo(function()
			return if backgroundExperience then backgroundExperience.voiceChannelId else nil
		end, { backgroundExperience })

		if v then
			local isLocalPlayerPartyVoiceEligible = useIsLocalPlayerPartyVoiceEligible()
			local isUserPartyVoiceEligible = useIsUserPartyVoiceEligible(v)
			local flag3 = useIsCurrentSquadPartyVoiceEligible() == true

			voiceIneligibleButton = flag3 and isLocalPlayerPartyVoiceEligible and not isUserPartyVoiceEligible

			muteVoiceButton = isLocalPlayerPartyVoiceEligible and flag3 and isUserPartyVoiceEligible and not flag2
		end
	end

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local currentSquadParentChannelId = useCurrentSquadParentChannelId()
	local getConversationFromId = squadExternalContract.useGetConversationFromId(currentSquadParentChannelId or "")

	local getPresenceByUserId = useGetPresenceByUserId(tostring(p))

	return React.useMemo(function()
		local v = {
			VoiceIneligibleButton = voiceIneligibleButton,
			JoinButton = isPresenceJoinable(getPresenceByUserId),
			RemoveUserButton = getConversationFromId
				and getConversationFromId.type == Constants.CONVERSATION_CHANNEL_GROUP_TYPE
				and getConversationFromId.initiator == localUserId,
			ViewProfileButton = not flag,
			ReportButton = voiceChannelId and not flag2,
			MuteVoiceButton = muteVoiceButton,
		}

		local keys = {}

		for key, v2 in v do
			if v2 then
				table.insert(keys, key)
			end
		end

		return keys
	end, {
		voiceIneligibleButton,
		flag,
		voiceChannelId,
		flag2,
		getPresenceByUserId,
		getConversationFromId,
		localUserId,
		muteVoiceButton,
	})
end

return useSquadUserDropdownMenuButtons