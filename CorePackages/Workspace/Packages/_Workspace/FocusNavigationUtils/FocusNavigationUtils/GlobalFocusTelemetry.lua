local TelemetryService = game:GetService("TelemetryService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local v = {
	eventName = "GlobalAutoFocusFailureCounter",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 6, 17 },
	description = "Records the number of times we detect global autofocus failing. If focus is re-gained, this re-enables the app to increment the counter again.",
}

local options = {
	eventName = "GlobalAutoFocusRecoveryCounter",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 6, 17 },
	description = "Records the number of times we detect global autofocus recovery. If focus is regained then and lost again, this re-enables the app to increment the counter again.",
}

local v2 = {
	eventName = "GlobalAutoFocusFailureEvent",
	backends = { "Points" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 6, 17 },
	description = "Records data associated with global autofocus failing. If focus is re-gained, this re-enables the app to send another event.",
}

local function sendAutoFocusFailureCounter(list)
	local failureReason = #list == 0 and "NoFocusTargets" or "FocusingTargetFailed"
	TelemetryService:LogCounter(v, {
		customFields = { FailureReason = failureReason },
	})
end

local function sendAutoFocusRecoveryCounter()
	TelemetryService:LogCounter(options)
	if RunService:IsStudio() then
		warn("[GlobalFocusTelemetry] Global autofocus recovered")
	end
end

local function sendAutoFocusFailureEvent(
	instance,
	instances,
	instances2,
	instances3,
	prevRoute: string?,
	currentRoute: string?,
	overlayType: string?
)
	local customFields = {
		SelectedCoreObject =
			if GuiService.SelectedCoreObject then GuiService.SelectedCoreObject:GetFullName() else "nil",

		SelectedObject = if GuiService.SelectedObject then GuiService.SelectedObject:GetFullName() else "nil",
		FocusedGuiObject = if instance then instance:GetFullName() else "nil",
		OverlayType = overlayType,
		PrevRoute = prevRoute,
		CurrentRoute = currentRoute,
	}

	if instances then
		for k, instance2 in instances do
			customFields["PrevFocusTarget" .. k] = if instance2 then instance2:GetFullName() else "nil"
		end
	end

	for k, instance2 in instances2 do
		customFields["FocusTarget" .. k] = if instance2 then instance2:GetFullName() else "nil"
	end

	if instances3.moderationOverlay then
		customFields.FocusPriority = "ModerationOverlay"
	elseif instances3.centralOverlay then
		customFields.FocusPriority = "CentralOverlay"
	elseif instances3.contextualMenu then
		customFields.FocusPriority = "ContextualMenu"
	elseif instances3.popUp then
		customFields.FocusPriority = "PopUp"
	elseif instances3.peekView then
		customFields.FocusPriority = "PeekView"
	elseif instances3.routerView then
		customFields.FocusPriority = "RouterView"
	elseif instances3.subRouterView then
		customFields.FocusPriority = "SubRouterView"
	elseif instances3.globalNavBar then
		customFields.FocusPriority = "GlobalNavBar"
	elseif instances3.searchBar then
		customFields.FocusPriority = "SearchBar"
	elseif instances3.auxiliaryView then
		customFields.FocusPriority = "AuxiliaryView"
	elseif instances3.headerView then
		customFields.FocusPriority = "HeaderView"
	end

	for k, instance2 in pairs(instances3) do
		local text = k:gsub("^%l", string.upper)
		customFields["FocusSurface_" .. text] = if instance2 then instance2:GetFullName() else "nil"
	end

	TelemetryService:LogEvent(v2, {
		customFields = customFields,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
	})

	if RunService:IsStudio() then
		warn("[GlobalFocusTelemetry] Global Auto Focus Failed:", customFields)
	end
end

return {
	sendAutoFocusFailureCounter = sendAutoFocusFailureCounter,
	sendAutoFocusRecoveryCounter = sendAutoFocusRecoveryCounter,
	sendAutoFocusFailureEvent = sendAutoFocusFailureEvent,
}