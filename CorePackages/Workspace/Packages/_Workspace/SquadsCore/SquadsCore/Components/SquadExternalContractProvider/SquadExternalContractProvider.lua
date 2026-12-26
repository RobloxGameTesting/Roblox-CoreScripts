local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SquadExternalContractContext = require(script.Parent.SquadExternalContractContext)
local SquadContractType = require(script.Parent.SquadContractType)
local SquadViewFlags = require(script.Parent.SquadViewFlags)

local Analytics = require(SquadsCore.Analytics)
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local SquadExperienceInviteSource = require(SquadsCore.Enums.SquadExperienceInviteSource)
local useCurrentSquadId = require(SquadsCore.Hooks).useCurrentSquadId

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local FFlagEnableSquadTopBannerWideMode = SharedFlags.FFlagEnableSquadTopBannerWideMode
local FFlagEnableSquadRegroupExperimentation = SharedFlags.FFlagEnableSquadRegroupExperimentation

local function SquadExternalContractProvider(props)
	local state, setState = React.useState(SquadViewFlags.None)

	local v = if FFlagEnableSquadTopBannerWideMode
		then props.contract.useSquadTopBannerManager()
		else React.useMemo(function()
			return {
				disableSquadTopBanner = function(_, _) end,
				useSquadTopBannerDisabled = function(): boolean
					return false
				end,
			}
		end, {})

	local result = React.useMemo(Analytics.Analytics, {})
	local squadId = useCurrentSquadId()
	local fireSquadAnalytics = React.useCallback(function(p, p2)
		p2 = Cryo.Dictionary.join(p2, {
			squadId = squadId,
			squadLocation = props.squadLocation,
		})

		result.fireAnalyticsEvent(p, p2)
	end, { squadId, props.squadLocation })

	local value = {
		closeSquadPrompt = props.contract.closeSquadPrompt,
		createFriendConversation = props.contract.createFriendConversation,
		createConversation = props.contract.createConversation,
		disableSquadTopBanner = v.disableSquadTopBanner,
		fetchParentChannelDetails = props.contract.fetchParentChannelDetails,
		fireSquadAnalytics = fireSquadAnalytics,
		inviteToParentChannel = props.contract.inviteToParentChannel,
		navigateIntoSquadLobby = props.contract.navigateIntoSquadLobby,
		removeUserFromParentChannel = props.contract.removeUserFromParentChannel,
		setSquadPrompt = props.contract.setSquadPrompt,
		showSearchOverlay = props.contract.showSearchOverlay,
		squadLocation = props.squadLocation,
		updateSquadViewFlags = React.useCallback(function(p: number, flag: boolean)
			if flag then
				setState(function(p2)
					return bit32.bor(p2, p)
				end)
			else
				setState(function(p2)
					return bit32.band(p2, bit32.bnot(p))
				end)
			end
		end, {}),
		useGetConversationFromId = props.contract.useGetConversationFromId,
		useIsChatUserMessagesEnabled = props.contract.useIsChatUserMessagesEnabled,
		useParentChannelHasGroupUp = props.contract.useParentChannelHasGroupUp,
		useParentChannelHasSquadAccess = props.contract.useParentChannelHasSquadAccess,
		useParentChannelIsPartyVoiceEligible = props.contract.useParentChannelIsPartyVoiceEligible,
		useParentChannelTitleSelector = props.contract.useParentChannelTitleSelector,
		useSquadRootView = props.contract.useSquadRootView,
		useSquadTopBannerDisabled = v.useSquadTopBannerDisabled,
		useIsChatEnabled = props.contract.useIsChatEnabled,
		useIsLoadingChatSettings = props.contract.useIsLoadingChatSettings,
		useSquadViewFlags = React.useCallback(function()
			return state
		end, { state }),
		shouldShowOSAForConversation = props.contract.shouldShowOSAForConversation,
		showGroupOSADialog = props.contract.showGroupOSADialog,
	}

	if FFlagEnableSquadRegroupExperimentation and props.contract.createExperienceInvite then
		function value.createExperienceInvite(p: string, value2)
			return props.contract.createExperienceInvite(p, value, value2)
		end
	end

	return React.createElement(SquadExternalContractContext.Provider, { value = value }, props.children)
end

return SquadExternalContractProvider