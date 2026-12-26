local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local VirtualEvents = require(parent.VirtualEvents)

local AppPage = require(parent.RobloxAppEnums).AppPage
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local executeAction = SduiCoreSystem.executeAction
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry
local getExperienceEventInfoStore = DataHydration.ExperienceEvents.getExperienceEventInfoStore
local getSduiPageEntrySnackbarStore = SduiSharedUtilities.getSduiPageEntrySnackbarStore

local FFlagEventRsvpPushUpsellEnabled = require(parent.SharedFlags).FFlagEventRsvpPushUpsellEnabled
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local defineFastInt = game:DefineFastInt("EventRsvpPushUpsellDelayMs", 1500)

local appPageSet = {
	[AppPage.ExperienceDetail] = true,
	[AppPage.GameDetail] = true,
	[AppPage.EventDetails] = true,
}

local function showRsvpSuccessToast(data, entryPointKey: string, eventName: string, eventTime: string)
	local formatted = data.dependencies.localization:Format("Feature.VirtualEvents.Label.ReminderSetForEventTime")
	local title = formatted:gsub("{(.-)}", {
		eventName = eventName,
		eventTime = eventTime,
	})

	getSduiPageEntrySnackbarStore().show(entryPointKey, {
		title = title,
		icon = Foundation.Enums.IconName.CircleCheck,
	})
end

local function requestPushUpsell(p, data, eventId: string, universeId: string, onSettled)
	if getSduiActionHandlerRegistry().getActionHandlerConfig(SduiActionType.FetchPrompts) == nil then
		onSettled(false)
		return
	end
	local clientAttributes = { eventId = eventId }
	if universeId ~= "" then
		clientAttributes.universeId = universeId
	end
	executeAction({
		actionType = SduiActionType.FetchPrompts,
		actionParams = {
			entryPoint = "AppEventRsvpGoing",
			clientAttributes = clientAttributes,
			includePushPermissionClientAttributes = true,
			onSettled = onSettled,
		},
	}, p, data)
end

local function ignoreSettled(_: boolean) end

local function getCurrentPage(data) -- 2 equivalent calls inferred from this helper
	local NavigationRodux = require(parent.NavigationRodux)
	local page
	data.dependencies.dispatch(function(object)
		if FFlagSignalsNavP3Dispatch then
			page = NavigationRodux.GetLegacyNavigationStore(false).getCurrentPage(false)
		else
			page = NavigationRodux.Selectors.selectCurrentLegacyPage(object:getState())
		end
	end)
	return page
end

local function isStillOnRsvpPage(data, currentPage, text: string): boolean
	local currentPage2 = getCurrentPage(data) -- inferred equivalent call
	if currentPage2 == nil then
		return false
	end
	if currentPage ~= nil and currentPage.rnKey ~= nil and currentPage2.rnKey == currentPage.rnKey then
		return true
	end
	local extraProps = currentPage2.extraProps
	return currentPage2.name == AppPage.EventDetails
		and extraProps ~= nil
		and tostring(extraProps.eventId or extraProps.virtualEventId) == text
end

local function handleGoingWithPushUpsell(
	experienceEventInfoStore,
	eventId: string,
	entryPointKey: string,
	shouldSeeNotificationsUpsellModal: boolean,
	currentPage,
	p,
	p2,
	data
)
	local actionParams = p and p.actionParams or {}
	local notificationsModalIdentifier = actionParams.notificationsModalIdentifier
	local actionTelemetryFieldValue = tostring(getActionTelemetryFieldValue(p, p2, "universeId", ""))

	local function openEventNotificationsModal() -- 2 equivalent calls inferred from this helper
		data.dependencies.dispatch(setCentralOverlay(CentralOverlayType.SduiOverlay, {
			configKey = data.configKey,
			identifier = notificationsModalIdentifier,
			appPage = data.appPage,
		}))
	end

	local function getEventInfo() -- 2 equivalent calls inferred from this helper
		local experienceEventInfo = experienceEventInfoStore.getExperienceEventInfo(eventId)
		return experienceEventInfo and experienceEventInfo.data and experienceEventInfo.data(false)
	end

	if shouldSeeNotificationsUpsellModal and notificationsModalIdentifier then
		local success = pcall(
			requestPushUpsell,
			p2,
			data,
			tostring(eventId),
			actionTelemetryFieldValue,
			function(flag: boolean)
				if not flag then
					openEventNotificationsModal() -- inferred equivalent call
				end
			end
		)

		if not success then
			openEventNotificationsModal() -- inferred equivalent call
		end
		return
	end
	local eventInfo = getEventInfo() -- inferred equivalent call
	if not eventInfo then
		return
	end
	local title = eventInfo.title

	local derivedField = experienceEventInfoStore.calculateDerivedField(
		"formattedStartDate",
		eventInfo,
		false,
		data.dependencies.localization
	)

	if not title or not derivedField or not eventInfo.userRsvp then
		return
	end
	showRsvpSuccessToast(data, entryPointKey, title, derivedField)
	task.delay(defineFastInt / 1000, function()
		local eventInfo = getEventInfo() -- inferred equivalent call
		if not eventInfo or not eventInfo.userRsvp then
			return
		end
		if not isStillOnRsvpPage(data, currentPage, tostring(eventId)) then
			return
		end
		requestPushUpsell(p2, data, tostring(eventId), actionTelemetryFieldValue, ignoreSettled)
	end)
end

local function SduiRsvpToEventAction(p, p2, data, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "RsvpToEvent", message = "Missing actionParams" },
			data.appPage
		)
		return
	end

	assert(actionParams, "actionParams must exist")

	local eventId = actionParams.eventId
	if eventId == nil then
		data.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "RsvpToEvent", message = "Missing eventId", propName = "eventId" },
			data.appPage
		)
		return
	end

	local userRsvp = actionParams.userRsvp

	VirtualEvents.fireVirtualEventRSVP({
		virtualEventId = tostring(eventId),
		universeId = tostring(getActionTelemetryFieldValue(p, p2, "universeId", "")),
		channel = tostring(getActionTelemetryFieldValue(p, p2, "channel", "")),
		status = userRsvp and "going" or "notGoing",
	})

	local currentPage = if FFlagEventRsvpPushUpsellEnabled and userRsvp == true and appPageSet[data.appPage]
		then getCurrentPage(data) -- inferred equivalent call
		else nil

	local experienceEventInfoStore = getExperienceEventInfoStore(false)
	local result = experienceEventInfoStore.patchRsvpStatus(eventId, userRsvp)

	if result then
		local entryPointKey = actionParams.entryPointKey or data.configKey

		result:andThen(function(p3)
			if userRsvp ~= true or not entryPointKey then
				return
			end

			local shouldSeeNotificationsUpsellModal = p3 and p3.shouldSeeNotificationsUpsellModal == true

			if FFlagEventRsvpPushUpsellEnabled and appPageSet[data.appPage] then
				handleGoingWithPushUpsell(
					experienceEventInfoStore,
					eventId,
					entryPointKey,
					shouldSeeNotificationsUpsellModal,
					currentPage,
					p,
					p2,
					data
				)
				return
			end

			local notificationsModalIdentifier = actionParams.notificationsModalIdentifier
			if shouldSeeNotificationsUpsellModal and notificationsModalIdentifier then
				data.dependencies.dispatch(setCentralOverlay(CentralOverlayType.SduiOverlay, {
					configKey = data.configKey,
					identifier = notificationsModalIdentifier,
					appPage = data.appPage,
				}))
				return
			end

			local experienceEventInfo = experienceEventInfoStore.getExperienceEventInfo(eventId)
			local data2 = experienceEventInfo and experienceEventInfo.data and experienceEventInfo.data(false)
			if not data2 then
				return
			end
			local title = data2.title
			local derivedField = experienceEventInfoStore.calculateDerivedField(
				"formattedStartDate",
				data2,
				false,
				data.dependencies.localization
			)
			if title and derivedField and data2.userRsvp then
				showRsvpSuccessToast(data, entryPointKey, title, derivedField)
			end
		end)
			:catch(
				function()
					return nil
				end
			)
	end
end

return SduiRsvpToEventAction