local LocalizationService = game:GetService("LocalizationService")
local AppStorageService = game:GetService("AppStorageService")

local Package = script.Parent.Parent
local NotificationModalsManager = require(Package.NotificationModalsManager)
local default = require(Package.PermissionsProtocol).PermissionsProtocol.default
local default2 = require(Package.LoggingProtocol).default
local Localization = require(Package.RobloxAppLocales).Localization
local sendEventDeferred = require(Package.NotificationsCommon).sendEventDeferred

local PushNotificationsUpsellModal = require(script.Parent.Components.PushNotificationsUpsellModal)
local NotificationsUpsellConstants = require(script.Parent.NotificationsUpsellConstants)
local ModalEventConstants = require(script.Parent.Analytics.ModalEventConstants)
local PushUpsellEventName = require(script.Parent.Analytics.RobloxTelemetryConfigs.PushUpsellEventName)

local PushNotificationsUpsellUtils = require(script.Parent.Util.PushNotificationsUpsellUtils)
local mergeEventFields = require(script.Parent.Util.mergeEventFields)
local Promise = require(Package.Promise)
local UniversalAppPolicy = require(Package.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local FIntPushUpsellCooldownPeriod = require(script.Parent.Flags.FIntPushUpsellCooldownPeriod)
local FIntPushUpsellMaxPromptCount = require(script.Parent.Flags.FIntPushUpsellMaxPromptCount)
local FIntPushUpsellChatCooldownPeriod = require(script.Parent.Flags.FIntPushUpsellChatCooldownPeriod)
local FIntPushUpsellChatMaxPromptCount = require(script.Parent.Flags.FIntPushUpsellChatMaxPromptCount)

local GetFFlagEnablePushNotificationsUpsellModal = require(Package.SharedFlags).GetFFlagEnablePushNotificationsUpsellModal

local GetFFlagLuaAppPushUpsellDeprecateOldEvents = require(Package.SharedFlags).GetFFlagLuaAppPushUpsellDeprecateOldEvents

local FFlagNotificationsUpsellUseRequestPushPermissionHelper = require(Package.SharedFlags).FFlagNotificationsUpsellUseRequestPushPermissionHelper

local requestPushNotificationPermission = if FFlagNotificationsUpsellUseRequestPushPermissionHelper
	then require(script.Parent.requestPushNotificationPermission)
	else nil

local FFlagPushNotificationsUpsellPassClientAttributesToPrompts = require(Package.SharedFlags).FFlagPushNotificationsUpsellPassClientAttributesToPrompts
local defineFastFlag = game:DefineFastFlag("CacheShouldShowPushUpsellHideResponse", false)

local defineFastInt = game:DefineFastInt("ShouldShowPushUpsellHideResponseCacheExpirationTime", 6)

local flag = false
local lastTime = 0
local currentPromise

local function getPushNotificationPermissionUpsellStatus()
	if currentPromise ~= nil then
		return currentPromise
	end

	local shouldShowUpsell = default:shouldShowUpsell({ default.Permissions.POST_NOTIFICATIONS })

	local promise = shouldShowUpsell:andThen(function(p)
		return p.upsellStatus or "UNKNOWN"
	end, function()
		return "ERROR"
	end)
	currentPromise = promise
	promise:finally(function()
		if currentPromise == promise then
			currentPromise = nil
		end
	end)

	return promise
end

local function shouldShowUpsellHome(flag2: boolean?)
	if defineFastFlag and (os.time() - lastTime) / 3600 < defineFastInt and flag then
		return Promise.resolve(false)
	end

	local pushUpsellPromptedCount = PushNotificationsUpsellUtils.getPushUpsellPromptedCount(
		AppStorageService,
		NotificationsUpsellConstants.LocalStorageKeys.PromptShownCount
	)

	local timestamp
	if flag2 then
		timestamp = PushNotificationsUpsellUtils.getPushEduUpsellResponseTimestamp(AppStorageService)
	else
		timestamp = PushNotificationsUpsellUtils.getPushSysUpsellPromptTimestamp(AppStorageService)
	end

	local flag3 = false

	if pushUpsellPromptedCount >= 0 and timestamp >= 0 then
		local days = (os.time() - timestamp) / 86400
		flag3 = pushUpsellPromptedCount < FIntPushUpsellMaxPromptCount
			and (days >= FIntPushUpsellCooldownPeriod or timestamp == 0)
	end

	if flag3 then
		if FFlagPushNotificationsUpsellPassClientAttributesToPrompts then
			return getPushNotificationPermissionUpsellStatus():andThen(function(show)
				return Promise.resolve(show == default.UpsellStatus.SHOW)
			end)
		end

		return default:shouldShowUpsell({ default.Permissions.POST_NOTIFICATIONS }):andThen(function(p)
			if p.upsellStatus and p.upsellStatus == default.UpsellStatus.SHOW then
				return Promise.resolve(true)
			end

			if defineFastFlag then
				flag = true
				lastTime = os.time()
			end
			return Promise.resolve(false)
		end, function(_)
			return Promise.resolve(false)
		end)
	end

	return Promise.resolve(false)
end

local function userHasRespondedToPushUpsellChat(): boolean -- 1 equivalent call inferred from this helper
	local pushUpsellPromptedCount = PushNotificationsUpsellUtils.getPushUpsellPromptedCount(
		AppStorageService,
		NotificationsUpsellConstants.LocalStorageKeys.ChatPromptShownCount
	)
	return pushUpsellPromptedCount < 0 or pushUpsellPromptedCount >= FIntPushUpsellChatMaxPromptCount
end

local function userHasRespondedToUpsellPromptLessThanCooldownPeriod(): boolean -- 1 equivalent call inferred from this helper
	local pushSysUpsellPromptTimestamp = PushNotificationsUpsellUtils.getPushSysUpsellPromptTimestamp(AppStorageService)
	return pushSysUpsellPromptTimestamp >= 0
		and (os.time() - pushSysUpsellPromptTimestamp) / 86400 < FIntPushUpsellChatCooldownPeriod
end

local function shouldShowRationale()
	return default:shouldShowRationale({ default.Permissions.POST_NOTIFICATIONS }):andThen(function(p)
		return Promise.resolve(p.upsellStatus == default.UpsellStatus.SHOW)
	end)
		:catch(function(_)
			return Promise.resolve(false)
		end)
end

local function shouldShowUpsellChat(_: boolean?)
	if userHasRespondedToPushUpsellChat() or userHasRespondedToUpsellPromptLessThanCooldownPeriod() then -- inferred equivalent call
		return Promise.resolve(false)
	end

	return shouldShowRationale()
		:andThen(function(flag)
			return if flag then Promise.resolve(true) else Promise.resolve(false)
		end)
		:catch(function(_)
			return Promise.resolve(false)
		end)
end

local function shouldShowUpsell(p: string, flag: boolean?)
	if not GetFFlagEnablePushNotificationsUpsellModal() then
		return Promise.resolve(false)
	end

	local appFeaturePolicies = getAppFeaturePolicies()
	if
		not appFeaturePolicies.getNotificationsCanReceivePush()
		or not appFeaturePolicies.getPushNotificationsUpsell()
	then
		return Promise.resolve(false)
	end

	if p == NotificationsUpsellConstants.ModalKey.PushUpsellHome then
		return shouldShowUpsellHome(flag)
	elseif p == NotificationsUpsellConstants.ModalKey.PushUpsellChat then
		return shouldShowUpsellChat(flag)
	end
end

local function openModal(key: string, flag: boolean?, value: string?, extraEventFields)
	if not GetFFlagEnablePushNotificationsUpsellModal() then
		return
	end

	if flag then
		local function closeCallback()
			if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
				sendEventDeferred(
					ModalEventConstants.ModalContextPushEduUpsell,
					ModalEventConstants.OptInPushEventName,
					{ [ModalEventConstants.ActionType] = ModalEventConstants.Closed }
				)
			end
			default2:logRobloxTelemetryEvent(
				PushUpsellEventName,
				{},
				mergeEventFields({ [ModalEventConstants.ActionType] = ModalEventConstants.Closed }, extraEventFields),
				ModalEventConstants.ModalContextPushEduUpsell
			)
		end
		local function closeModal()
			NotificationModalsManager.CloseModal(key)
		end

		if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
			sendEventDeferred(ModalEventConstants.ModalContextPushEduUpsell, ModalEventConstants.OptInPushEventName, {
				[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
			})
		end

		default2:logRobloxTelemetryEvent(
			PushUpsellEventName,
			{},
			mergeEventFields({
				[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
				[ModalEventConstants.EntryPoint] = value or "",
			}, extraEventFields),
			ModalEventConstants.ModalContextPushEduUpsell
		)

		if key == NotificationsUpsellConstants.ModalKey.PushUpsellHome then
			PushNotificationsUpsellUtils.incrementPushUpsellPromptedCount(
				AppStorageService,
				NotificationsUpsellConstants.LocalStorageKeys.PromptShownCount
			)
		elseif key == NotificationsUpsellConstants.ModalKey.PushUpsellChat then
			PushNotificationsUpsellUtils.incrementPushUpsellPromptedCount(
				AppStorageService,
				NotificationsUpsellConstants.LocalStorageKeys.ChatPromptShownCount
			)
		end

		NotificationModalsManager.OpenModal(key, PushNotificationsUpsellModal, {
			CloseCallback = closeCallback,
			Props = {
				CloseModal = closeModal,
				TranslationKeys = NotificationsUpsellConstants.TranslationKeys[key],
				ExtraEventFields = extraEventFields,
			},
			DisableBackgroundDismiss = true,
			DisplayOrder = 2,
			Localization = Localization.new(LocalizationService.RobloxLocaleId),
		})
	else
		if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
			sendEventDeferred(ModalEventConstants.ModalContextSysUpsell, ModalEventConstants.OptInPushEventName, {
				[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
			})
		end
		default2:logRobloxTelemetryEvent(
			PushUpsellEventName,
			{},
			mergeEventFields({
				[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
				[ModalEventConstants.EntryPoint] = value or "",
			}, extraEventFields),
			ModalEventConstants.ModalContextSysUpsell
		)

		if FFlagNotificationsUpsellUseRequestPushPermissionHelper then
			requestPushNotificationPermission():andThen(function()
				if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
					sendEventDeferred(
						ModalEventConstants.ModalContextSysUpsell,
						ModalEventConstants.OptInPushEventName,
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess }
					)
				end
				default2:logRobloxTelemetryEvent(
					PushUpsellEventName,
					{},
					mergeEventFields(
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess },
						extraEventFields
					),
					ModalEventConstants.ModalContextSysUpsell
				)
			end, function()
				if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
					sendEventDeferred(
						ModalEventConstants.ModalContextSysUpsell,
						ModalEventConstants.OptInPushEventName,
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed }
					)
				end
				default2:logRobloxTelemetryEvent(
					PushUpsellEventName,
					{},
					mergeEventFields(
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed },
						extraEventFields
					),
					ModalEventConstants.ModalContextSysUpsell
				)
			end)
			return
		end

		default:requestPermissions({ default.Permissions.POST_NOTIFICATIONS }):andThen(function(_)
			PushNotificationsUpsellUtils.setPushSysUpsellPromptTimestamp(AppStorageService, os.time())
			PushNotificationsUpsellUtils.incrementPushUpsellPromptedCount(
				AppStorageService,
				NotificationsUpsellConstants.LocalStorageKeys.PromptShownCount
			)
			if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
				sendEventDeferred(ModalEventConstants.ModalContextSysUpsell, ModalEventConstants.OptInPushEventName, {
					[ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess,
				})
			end
			default2:logRobloxTelemetryEvent(
				PushUpsellEventName,
				{},
				mergeEventFields(
					{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess },
					extraEventFields
				),
				ModalEventConstants.ModalContextSysUpsell
			)
		end, function(_)
			if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
				sendEventDeferred(ModalEventConstants.ModalContextSysUpsell, ModalEventConstants.OptInPushEventName, {
					[ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed,
				})
			end
			default2:logRobloxTelemetryEvent(
				PushUpsellEventName,
				{},
				mergeEventFields(
					{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed },
					extraEventFields
				),
				ModalEventConstants.ModalContextSysUpsell
			)
		end)
	end
end

local function closeModal(p: string)
	NotificationModalsManager.CloseModal(p)
end

return {
	OpenModal = openModal,
	CloseModal = closeModal,
	ShouldShowUpsell = shouldShowUpsell,
	GetPushNotificationPermissionUpsellStatus = if FFlagPushNotificationsUpsellPassClientAttributesToPrompts
		then getPushNotificationPermissionUpsellStatus
		else nil,
}