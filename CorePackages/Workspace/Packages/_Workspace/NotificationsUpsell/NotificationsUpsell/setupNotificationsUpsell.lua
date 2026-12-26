local Package = script.Parent.Parent

local NotificationModalsManager = require(Package.NotificationModalsManager)
local NotificationsUpsellModal = require(script.Parent.Components.NotificationsUpsellModal)
local GetGameNameAndDescription = require(Package.GameDetailRodux).GetGameNameAndDescription

local FFlagLuaAppDefaultHttpRetry = require(Package.SharedFlags).FFlagLuaAppDefaultHttpRetry
local sendEventDeferred = require(Package.NotificationsCommon).sendEventDeferred
local ModalEventConstants = require(script.Parent.Analytics.ModalEventConstants)

local HttpRequest = require(Package.HttpRequest)
local config = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("SetupNotificationsUpsellHttpRetryCount", 4) else nil,
})

local defineFastFlag = game:DefineFastFlag("NotificationsUpsellDisableBackgroundDismiss", false)

local function openModal(experienceId: string)
	local function closeCallback()
		game:GetService("ExperienceNotificationService"):InvokeOptInPromptClosed()
		sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
			[ModalEventConstants.ActionType] = ModalEventConstants.Closed,
			[ModalEventConstants.UniverseId] = experienceId,
		})
	end
	local function closeModal()
		NotificationModalsManager.CloseModal("UENUpsell")
	end

	local v = false
	local v2
	if experienceId ~= "0" and experienceId ~= "" then
		v, v2 = GetGameNameAndDescription(config, experienceId):andThen(function(p)
			return p and p.Name
		end, function()
			return nil
		end):await()
	end

	sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
		[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
		[ModalEventConstants.UniverseId] = experienceId,
	})

	NotificationModalsManager.OpenModal("UENUpsell", NotificationsUpsellModal, {
		CloseCallback = closeCallback,
		Props = {
			CloseModal = closeModal,
			ExperienceId = experienceId,
			ExperienceName = if v then v2 else nil,
		},
		DisableBackgroundDismiss = if defineFastFlag then true else nil,
	})
end

return function()
	game:GetService("ExperienceNotificationService").PromptOptInRequested:Connect(function()
		openModal(tostring(game.GameId))
	end)
end