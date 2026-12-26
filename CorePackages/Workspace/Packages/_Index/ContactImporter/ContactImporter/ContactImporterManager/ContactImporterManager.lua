local Package = script.Parent.Parent
local AppStorageService = game:GetService("AppStorageService")
local MessageBusService = game:GetService("MessageBusService")
local parent = Package.Parent

local dependencies = require(Package.dependencies)

local React = require(parent.React)
local Dash = require(parent.Dash)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SocialCommon = require(parent.SocialCommon)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local AnalyticsFactory = SocialLuaAnalytics.Analytics.AnalyticsFactory
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService
local EventTypes = SocialLuaAnalytics.Analytics.Enums.EventTypes
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts

local useFetchContactImporterInfoOnce = require(Package.Utils).useFetchContactImporterInfoOnce
local useAutoSyncContacts = require(Package.Utils).useAutoSyncContacts
local userIdExists = SocialCommon.Utils.userIdExists
local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol
local UserProfiles = require(parent.UserProfiles)

local useLocalUserId = RobloxAppHooks.useLocalUserId

local UniversalAppPolicy = dependencies.UniversalAppPolicy
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies

local defineFastFlag = game:DefineFastFlag("EarlierFetchTimeForFriendsCarousel_v1", false)
local defineFastFlag2 = game:DefineFastFlag("PrefetchProfileNamesOnStartup_v2", false)

local FFlagRegisterQRCodeKeyInEngine = require(parent.SharedFlags).FFlagRegisterQRCodeKeyInEngine

local useSignalState = require(parent.SignalsReact).useSignalState
local DataHydration = require(parent.DataHydration)
local friendsStore = DataHydration.Friends.FriendsStore.get()
local FriendsRequests = require(parent.DataHydration.FriendsRequests)
local UnseenRequestsStore = FriendsRequests.UnseenRequestsStore

local FriendsRecommendations = require(parent.DataHydration.FriendsRecommendations)
local FriendsRecommendationsStore = FriendsRecommendations.FriendsRecommendationsStore
local DataSource = FriendsRecommendations.Enums.DataSource
local text = FFlagRegisterQRCodeKeyInEngine and "ProfileQrCodeCameraSettingsModalSeen" or "ScreenshotEventTracking"
local messageId = MessageBusService:GetMessageId("Realtime", "appResume")

local userProfileStore = if defineFastFlag2 then UserProfiles.Stores.UserProfileStore.get() else nil

local eventStream = {
	ProfileQRCodeCameraSettingsModalSeen = {
		context = Contexts.ProfileQRCode,
		eventType = EventTypes.SettingsModalSeenSinceLastAppStart,
		formatRulesForAdditionalInfo = { cameraPermissionResponseStatus = Dash.identity },
	},
}

local function Container(p)
	local localUserId = useLocalUserId()

	local isContactImporterPolicyEnabled = p.isContactImporterPolicyEnabled
		or getAppFeaturePolicies().getContactImporterEnabled()

	useFetchContactImporterInfoOnce({ policyIsEnabled = isContactImporterPolicyEnabled })

	local friends
	if defineFastFlag then
		local allFriends = React.useMemo(function()
			return friendsStore.GetAllFriends()
		end, {})

		local signalState = useSignalState(allFriends)
		friends = signalState and signalState.friends or nil

		React.useEffect(function()
			friendsStore.GetOnlineFriends()
		end, {})
	end

	if defineFastFlag2 then
		local friends2 = friends

		React.useEffect(function()
			if userIdExists(localUserId) then
				local list = { tostring(localUserId) }

				if friends2 then
					for _, friend in friends2 do
						if friend and friend.id then
							table.insert(list, tostring(friend.id))
						end
					end
				end

				userProfileStore.fetchNamesByUserIds(list)
			end
		end, { localUserId, friends2 })
	end

	React.useEffect(function()
		if getAppFeaturePolicies().getSocialGraphSyncEnabled() then
			FriendsRecommendationsStore.get().getFriendsRecommendations(DataSource.HomepageFriendsCarousel)
		end
	end, { localUserId })

	useAutoSyncContacts(isContactImporterPolicyEnabled)

	React.useEffect(function()
		if userIdExists(localUserId) then
			friendsStore.GetFriendsCountByUserId(tostring(localUserId))
		end
	end, { localUserId })

	React.useEffect(function()
		if userIdExists(localUserId) then
			UnseenRequestsStore.get().getUnseenRequestCount()
			local connection = MessageBusService:Subscribe(
				messageId,
				function()
					UnseenRequestsStore.get().refetchUnseenRequestCount()
				end,
				false,
				true
			)
			return function()
				connection:Disconnect()
			end
		end
		return function() end
	end, { localUserId })

	local result = React.useMemo(function()
		return AnalyticsFactory.setUpAnalyticsFactory({
			eventLists = { EventStream = eventStream },
			analyticsImpl = { EventStream = DefaultAnalyticsService.EventStream },
		})()
	end, {})
	React.useEffect(function()
		local item = AppStorageService:GetItem(text)
		if item == "true" then
			PermissionsProtocol.default:checkOrRequestPermissions({
				PermissionsProtocol.Permissions.CAMERA_ACCESS,
			}):andThen(function(cameraPermissionResponseStatus)
				result.fireAnalyticsEvent("ProfileQRCodeCameraSettingsModalSeen", {
					cameraPermissionResponseStatus = cameraPermissionResponseStatus,
				})
			end)
			AppStorageService:SetItem(text, "false")
			AppStorageService:Flush()
		end
	end, { localUserId, result })

	return nil
end

return UniversalAppPolicy.connect(function(p)
	return { isContactImporterPolicyEnabled = p.getContactImporterEnabled() }
end)(Container)