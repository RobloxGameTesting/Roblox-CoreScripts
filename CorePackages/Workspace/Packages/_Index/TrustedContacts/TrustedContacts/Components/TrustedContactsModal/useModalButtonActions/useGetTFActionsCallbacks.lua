local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local DataHydration = require(parent.DataHydration)
local contexts = require(parent.SocialLuaAnalytics).Analytics.Enums.Contexts
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local UserProfiles = require(parent.UserProfiles)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AmpUpsell = require(parent.AmpUpsell)

local Analytics = require(TrustedContacts.Analytics)
local EventNames = Analytics.EventNames

local FFlagTCUpdateProfileCTAButton = require(parent.SharedFlags).FFlagTCUpdateProfileCTAButton
local FFlagTrustedFriendsLinkVPC = require(TrustedContacts.Flags.FFlagTrustedFriendsLinkVPC)
local FFlagTFUpdateAnalytics = require(TrustedContacts.Flags.FFlagTFUpdateAnalytics)

local FFlagEnableTrustedFriendsWizardVPCPrologue = require(TrustedContacts.Flags.FFlagEnableTrustedFriendsWizardVPCPrologue)
local FFlagLuaAppTrustedContactsVpcUseUfo = require(TrustedContacts.Flags.FFlagLuaAppTrustedContactsVpcUseUfo)

local fFlagEnableAmpWizardVPCNavigationFix = FFlagEnableTrustedFriendsWizardVPCPrologue
	and AmpUpsell.GetFFlagEnableAmpVPCPrologue()
	and AmpUpsell.GetFFlagEnableReusableVPCPrologue()
	and AmpUpsell.GetFFlagEnableAmpWizardVPCNavigationFix()

local FStringConnectionGraphCoreAmpNameSpace = require(parent.SharedFlags).FStringConnectionGraphCoreAmpNameSpace

local Types = require(TrustedContacts.Common.Types)

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local function useGetTFActionsCallbacks(value: string, data)
	local fireAnalyticsEvent = data.fireAnalyticsEvent

	local navigation = useNavigation()
	local appPolicy = useAppPolicy(function(p)
		return p.getShareSheetEnabled()
	end)

	local combinedName = ""
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { value },
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})

	if userProfilesFetch and userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, value) or ""
	end

	local localization = useLocalization({
		isATrustedConnectionNowToast = {
			"Feature.Friends.TrustedFriend.Toast.IsATrustedFriendNow",
			name = combinedName,
		},
		linkCopiedToast = "Feature.Catalog.Toast.LinkCopied",
		trustedConnectionRequestSentToast = "Feature.Friends.TrustedFriend.Toast.TrustedFriendRequestSent",
		ask = fFlagEnableAmpWizardVPCNavigationFix and "Feature.Friends.Label.Ask" or nil,
		askYourParent = fFlagEnableAmpWizardVPCNavigationFix and "Feature.Friends.Label.AskYourParent" or nil,
		vpcRequired = fFlagEnableAmpWizardVPCNavigationFix and "Feature.Friends.Label.AddFriendVPC" or nil,
	})

	local onOkButtonPress = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TrustedFriendsModalOkClicked)
		if data.onAcknowledged then
			data.onAcknowledged()
		end
		data.closeModal()
	end, { data.closeModal, data.onAcknowledged, fireAnalyticsEvent })

	local onOpenVPCProloguePress = React.useCallback(
		function()
			fireAnalyticsEvent(EventNames.TrustedFriendsVPCPrologueOpened)

			local completionCallback
			if FFlagTCUpdateProfileCTAButton then
				if data.onRequestSent then
					completionCallback = data.onRequestSent
				elseif data.onRequestAccepted then
					completionCallback = data.onRequestAccepted
				end
			end

			local dismissModal = data.dismissModal
			local openAmpWizard = data.openAmpWizard
			if fFlagEnableAmpWizardVPCNavigationFix then
				local v = {
					featureName = "TriggerTrustedFriendVPCRecourse",
					completionCallback = function()
						if completionCallback then
							completionCallback()
						end
					end,
					recourseData = { targetUserId = value },
					entryPointEventCtx = contexts.TrustedFriendsVPCPrologue,
					extraParameters = { { name = "targetUser", type = "UserId", value = value } },
					nameSpace = FStringConnectionGraphCoreAmpNameSpace,
					usePrologue = true,
					prologueOptions = {
						config = {
							titleText = localization.askYourParent,
							bodyText = localization.vpcRequired,
							confirmText = localization.ask,
						},
						onConfirm = function()
							fireAnalyticsEvent(EventNames.TrustedFriendsVPCAskClicked)
						end,
						onCancel = function()
							fireAnalyticsEvent(EventNames.TrustedFriendsVPCCancelClicked)
						end,
					},
				}
				dismissModal()
				if FFlagLuaAppTrustedContactsVpcUseUfo then
					data.openVpc(v)
				else
					openAmpWizard(v)
				end
			else
				navigation.replace(AppPage.TrustedFriendsVPCPrologue, {
					userId = value,
					completionCallback = completionCallback,
				})
			end
		end,
		{
			fireAnalyticsEvent,
			navigation,
			value,
			if FFlagTCUpdateProfileCTAButton then data.onRequestSent else nil,
			if FFlagTCUpdateProfileCTAButton then data.onRequestAccepted else nil,
			if fFlagEnableAmpWizardVPCNavigationFix then data.dismissModal else nil,
			if fFlagEnableAmpWizardVPCNavigationFix then data.openAmpWizard else nil,
			if fFlagEnableAmpWizardVPCNavigationFix then localization else nil,
			if FFlagLuaAppTrustedContactsVpcUseUfo then data.openVpc else nil,
		}
	)

	local callback = React.useCallback(
		function()
			if FFlagTFUpdateAnalytics then
				fireAnalyticsEvent(EventNames.TCUpsellIsATrustedConnectionNowToastShown)
			else
				fireAnalyticsEvent(EventNames.TCUpsellAcceptTrustedConnectionClicked)
			end
			data.showToast(localization.isATrustedConnectionNowToast)
		end,
		{
			localization.isATrustedConnectionNowToast,
			fireAnalyticsEvent,
			data.showToast,
		}
	)

	local onCancelButtonPress = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TCUpsellCancelClicked)
		data.closeModal()
	end, { data.closeModal, fireAnalyticsEvent })

	local onAddViaLinkButtonPress = React.useCallback(
		function()
			fireAnalyticsEvent(EventNames.TCUpsellAddViaLinkClicked)
			trustedConnectionsStore.createTrustedFriendLink(value)
				:andThen(function(p)
					data.shareUrl({
						url = p.responseBody.link,
						context = contexts.TCUpsellModal,
					})
				end)
				:andThen(function()
					return data.onRequestSent and data.onRequestSent()
				end)
				:andThen(function()
					if not appPolicy then
						data.showToast(localization.linkCopiedToast)
					end
					data.closeModal()
				end)
				:catch(function()
					data.showGenericErrorModal()
					data.closeModal()
				end)
		end,
		{
			data.closeModal,
			data.showGenericErrorModal,
			data.onRequestSent,
			fireAnalyticsEvent,
			value,
			localization,
			appPolicy,
			data.shareUrl,
			data.showToast,
		}
	)

	local onAcceptRequestReceived = React.useCallback(function()
		if FFlagTFUpdateAnalytics then
			fireAnalyticsEvent(EventNames.TCUpsellAcceptTrustedConnectionClicked)
		end

		trustedConnectionsStore.acceptTrustedConnectionRequest(value)
			:andThen(function()
				callback()
			end)
			:andThen(function()
				return data.onRequestAccepted and data.onRequestAccepted()
			end)
			:andThen(function()
				data.closeModal()
			end)
			:catch(function()
				data.showGenericErrorModal()
			end)
	end, { data, value, callback, fireAnalyticsEvent })

	local onAddTrustedFriendFromLink = React.useCallback(function()
		if FFlagTFUpdateAnalytics then
			fireAnalyticsEvent(EventNames.TCUpsellAcceptTrustedConnectionClicked)
		end

		trustedConnectionsStore.addTrustedFriendFromLink(value, data.tokens or {})
			:andThen(function()
				callback()
			end)
			:andThen(if FFlagTCUpdateProfileCTAButton then function()
				return data.onRequestAccepted and data.onRequestAccepted()
			end else nil)
			:andThen(function()
				data.closeModal()
			end)
			:catch(function()
				data.showGenericErrorModal()
			end)
	end, { data, value, callback, fireAnalyticsEvent })

	local onSendTrustedConnectionRequest = React.useCallback(
		function()
			if FFlagTFUpdateAnalytics then
				fireAnalyticsEvent(EventNames.TCUpsellAddTrustedConnectionClicked)
			end

			trustedConnectionsStore.sendTrustedConnectionRequest(
				value,
				data.sentFromQrCode and "qr" or nil
			)
				:andThen(function()
					if not FFlagTFUpdateAnalytics then
						fireAnalyticsEvent(EventNames.TCUpsellAddTrustedConnectionClicked)
					end
					data.showToast(localization.trustedConnectionRequestSentToast)
				end)
				:andThen(function()
					return data.onRequestSent and data.onRequestSent()
				end)
				:andThen(function()
					data.closeModal()
				end)
				:catch(function()
					data.showGenericErrorModal()
				end)
		end,
		{
			data,
			value,
			localization,
			fireAnalyticsEvent,
			data.showToast,
		}
	)

	local v = if FFlagTrustedFriendsLinkVPC
		then React.useCallback(
			function()
				if FFlagTFUpdateAnalytics then
					fireAnalyticsEvent(EventNames.TCUpsellAcceptTrustedConnectionClicked)
				end

				trustedConnectionsStore.addTrustedFriendFromLink(value, data.tokens or {})
					:andThen(function()
						onOpenVPCProloguePress()
					end)
					:catch(function()
						data.showGenericErrorModal()
					end)
			end,
			{
				value,
				data.tokens,
				onOpenVPCProloguePress,
				data.showGenericErrorModal,
				fireAnalyticsEvent,
			}
		)
		else nil

	return {
		onOkButtonPress = onOkButtonPress,
		onOpenVPCProloguePress = onOpenVPCProloguePress,
		onCancelButtonPress = onCancelButtonPress,
		onAcceptRequestReceived = onAcceptRequestReceived,
		onAddTrustedFriendFromLink = onAddTrustedFriendFromLink,
		onSendTrustedConnectionRequest = onSendTrustedConnectionRequest,
		onAddViaLinkButtonPress = onAddViaLinkButtonPress,
		onAddTrustedFriendFromLinkWithVPC = if FFlagTrustedFriendsLinkVPC then v else nil,
	}
end

return useGetTFActionsCallbacks