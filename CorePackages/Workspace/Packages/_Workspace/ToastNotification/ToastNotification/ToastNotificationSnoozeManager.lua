local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local parent = script.Parent

local analyticsService = require(parent.analytics.analyticsService)
local dependencies = require(parent.dependencies)
local NotificationSnoozedSignal = require(parent.Signals).NotificationSnoozedSignal
local kind = require(parent.type)

local Cryo = dependencies.Cryo
local LocalStorage = dependencies.LocalStorage
local NotificationModalsManager = dependencies.NotificationModalsManager
local UIBlox = dependencies.UIBlox
local fFlagKeepSideSheetOpenBesideMenu = dependencies.SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local Images = UIBlox.App.ImageSet.Images

local LocalStorageKey = LocalStorage.Enums.LocalStorageKey

local ToastNotificationSnoozeManager = {}

ToastNotificationSnoozeManager.__index = ToastNotificationSnoozeManager

function ToastNotificationSnoozeManager:_batchNotificationAction(data, p: string)
	local notificationType
	if type(data.notificationType) == "table" then
		notificationType = data.notificationType
	else
		notificationType = { data.notificationType }
	end

	for _, key in ipairs(notificationType) do
		if p == kind.SnoozeActionEnum.Mute then
			self.snoozedNotificationTypes[key] = {
				durationMinutes = data.durationMinutes,
				snoozedTimestampMs = DateTime.now().UnixTimestampMillis,
			}
		elseif p == kind.SnoozeActionEnum.Unmute and self.snoozedNotificationTypes[key] then
			self.snoozedNotificationTypes[key] = nil
		end
	end

	self:_updateAppStorage()

	local context = data.context or ""
	for _, v in ipairs(notificationType) do
		local v2 = {
			action_type = p,
			duration_minutes = data.durationMinutes,
			notification_type = v,
		}

		self._eventStream.sendEventDeferred(context, "notificationSnoozedEvent", v2)

		NotificationSnoozedSignal:fire({
			actionType = p,
			context = data.context,
			durationMinutes = data.durationMinutes,
			notificationType = v,
		})
	end

	if data.modalMessage and data.modalMessage ~= "" then
		self:_showNotificationsModal(
			data.modalMessage,
			if fFlagKeepSideSheetOpenBesideMenu then data.displayOrder else nil
		)
	end
end

function ToastNotificationSnoozeManager._isExpiredSnooze(snoozedNotificationType): boolean
	return snoozedNotificationType.durationMinutes ~= -1
		and (DateTime.now().UnixTimestampMillis - snoozedNotificationType.snoozedTimestampMs) / 1000 >= snoozedNotificationType.durationMinutes * 60
end

function ToastNotificationSnoozeManager:_showNotificationsModal(toastTitle: string, displayOrder: number?)
	NotificationModalsManager.SetUIBloxToast({
		iconImage = Images["icons/common/notificationOn"],
		toastTitle = toastTitle,
	}, if fFlagKeepSideSheetOpenBesideMenu then displayOrder else nil)
end

function ToastNotificationSnoozeManager:_updateAppStorage()
	self._appStorageService:SetItem(
		LocalStorageKey.SnoozedNotificationTypesLocalStorageKey,
		HttpService:JSONEncode(self.snoozedNotificationTypes)
	)
	self._appStorageService:Flush()
end

function ToastNotificationSnoozeManager:unmuteNotification(data)
	self:_batchNotificationAction(data, kind.SnoozeActionEnum.Unmute)
end

function ToastNotificationSnoozeManager:snoozeNotification(data)
	self:_batchNotificationAction(data, kind.SnoozeActionEnum.Mute)
end

function ToastNotificationSnoozeManager:isSnoozedNotificationType(key: string): boolean
	if self.snoozedNotificationTypes[key] then
		if self._isExpiredSnooze(self.snoozedNotificationTypes[key]) then
			self.snoozedNotificationTypes = Cryo.Dictionary.omit(self.snoozedNotificationTypes, key)
			self:_updateAppStorage()
			return false
		end
		return true
	end

	return false
end

function ToastNotificationSnoozeManager.new(appStorageService)
	local self = {
		_appStorageService = appStorageService,
		_eventStream = analyticsService.EventStream,
		snoozedNotificationTypes = {},
	}

	setmetatable(self, ToastNotificationSnoozeManager)

	local snoozedNotificationTypes = {}
	local snoozedNotificationTypes2 = {}
	local flag = false

	local success, result = pcall(function()
		return self._appStorageService:GetItem(LocalStorageKey.SnoozedNotificationTypesLocalStorageKey)
	end)

	if success and result ~= "" then
		local success2, result2 = pcall(function()
			return HttpService:JSONDecode(result)
		end)
		if success2 then
			snoozedNotificationTypes = result2
		end
	end

	for k, snoozedNotificationType in pairs(snoozedNotificationTypes) do
		if self._isExpiredSnooze(snoozedNotificationType) then
			flag = true
		else
			snoozedNotificationTypes2[k] = snoozedNotificationType
		end
	end

	self.snoozedNotificationTypes = snoozedNotificationTypes2

	if flag then
		self:_updateAppStorage()
	end

	return self
end

ToastNotificationSnoozeManager.default = ToastNotificationSnoozeManager.new(AppStorageService)
return ToastNotificationSnoozeManager