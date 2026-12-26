local Package = script.Parent.Parent
local default = require(Package.LoggingProtocol).default
local React = require(Package.React)
local SharedFlags = require(Package.SharedFlags)
local Signals = require(Package.Signals)
local createSessionScopedSignal = require(Package.SignalsUtils).createSessionScopedSignal

local ModalEventConstants = require(script.Parent.Analytics.ModalEventConstants)
local PushUpsellEventName = require(script.Parent.Analytics.RobloxTelemetryConfigs.PushUpsellEventName)
local NotificationsUpsellConstants = require(script.Parent.NotificationsUpsellConstants)
local setupPushNotificationsUpsell = require(script.Parent.setupPushNotificationsUpsell)

local v = {
	[ModalEventConstants.EntryPoint] = ModalEventConstants.EntryPointChat,
	[ModalEventConstants.Variant] = ModalEventConstants.VariantLegacy,
}

local sessionScopedSignal, fn = createSessionScopedSignal(false)

local sessionScopedSignal2, fn2 = createSessionScopedSignal(false)

local function openLegacyUpsell() -- 1 equivalent call inferred from this helper
	local pushUpsellChat = NotificationsUpsellConstants.ModalKey.PushUpsellChat
	setupPushNotificationsUpsell.ShouldShowUpsell(pushUpsellChat):andThen(function(flag)
		if not flag then
			return
		end
		default:logRobloxTelemetryEvent(PushUpsellEventName, {}, {
			[ModalEventConstants.ActionType] = ModalEventConstants.ShouldRequest,
			[ModalEventConstants.EntryPoint] = ModalEventConstants.EntryPointChat,
			[ModalEventConstants.Variant] = ModalEventConstants.VariantLegacy,
		}, ModalEventConstants.ModalContextPushEduUpsell)
		setupPushNotificationsUpsell.OpenModal(pushUpsellChat, true, ModalEventConstants.EntryPointChat, v)
	end)
end

local function handlePromptsResponse(p)
	if sessionScopedSignal(false) or type(p) ~= "table" then
		return
	end

	local custom_prompts = p.custom_prompts

	if
		type(custom_prompts) ~= "table"
		or custom_prompts[SharedFlags.FStringChatPushUpsellLegacyCustomPromptName] == nil
	then
		return
	end

	fn(true)
	fn2(true)
end

local function useOpenPendingLegacyUpsell()
	React.useEffect(function()
		return Signals.createEffect(function(p)
			if sessionScopedSignal2(p) then
				fn2(false)
				openLegacyUpsell() -- inferred equivalent call
			end
		end)
	end, {})
end

return {
	handlePromptsResponse = handlePromptsResponse,
	useOpenPendingLegacyUpsell = useOpenPendingLegacyUpsell,
}