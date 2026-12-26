local HttpService = game:GetService("HttpService")
local MessageBusService = game:GetService("MessageBusService")
local NotificationService = game:GetService("NotificationService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local ToastNotification = require(parent.ToastNotification)
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)

local GetCreatorAgentResumeStore = require(BuildExperience.Stores.GetCreatorAgentResumeStore)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)
local getCurrentExperienceProject = require(BuildExperience.utils.getCurrentExperienceProject)
local AdsCampaignNotification = require(BuildExperience.utils.AdsCampaignNotification)
local openDeepLink = require(parent.BuildExperiencePlaytestLaunch.openDeepLink)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceHomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceHomeTelemetry)
local FFlagBuildAdUpsell = require(parent.SharedFlags).FFlagBuildAdUpsell

local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagConnectionRelaunchBuildPlaytest = require(parent.SharedFlags).FFlagConnectionRelaunchBuildPlaytest

local PlaytestRejoin = if FFlagBuildExperienceLibrary or FFlagConnectionRelaunchBuildPlaytest
	then require(parent.BuildExperiencePlaytestLaunch.PlaytestRejoin)
	else nil

local FFlagBuildExperienceLibraryAppTheme = require(parent.SharedFlags).FFlagBuildExperienceLibraryAppTheme

local useReportAppThemeToBuildLaunch =
	if FFlagBuildExperienceLibraryAppTheme then require(BuildExperience.utils.useReportAppThemeToBuildLaunch) else nil

local ResumeNotification = CreatorAgentChat.ResumeNotification
local LifecycleEvents = ToastNotification.LifecycleEvents
local default = ToastNotificationsProtocol.ToastNotificationProtocol.default
local ToastNotificationProtocolConstants = ToastNotificationsProtocol.ToastNotificationProtocolConstants

local function disconnect(connection) -- 1 equivalent call inferred from this helper
	if connection == nil then
		return
	end
	if typeof(connection.Disconnect) == "function" then
		connection:Disconnect()
	elseif typeof(connection.disconnect) == "function" then
		connection:disconnect()
	end
end

local function decodeActionParams(data)
	local visualItem = if typeof(data) == "table" then data.visualItem else nil
	local actionEventParams = if typeof(visualItem) == "table" then visualItem.actionEventParams else nil
	if typeof(actionEventParams) ~= "string" or actionEventParams == "" then
		return nil
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, actionEventParams)
	if not success or typeof(result) ~= "table" then
		return nil
	end

	local sessionId = result.sessionId
	if typeof(sessionId) ~= "string" or sessionId == "" then
		return nil
	end

	local kind = result.kind
	if kind ~= "turn_end" and kind ~= "local_tool_call" then
		return nil
	end

	local universeId = result.universeId
	return {
		kind = kind,
		sessionId = sessionId,
		universeId = if typeof(universeId) == "number" then universeId else nil,
	}
end

local function publishToast(classifyRtnDetail) -- 1 equivalent call inferred from this helper
	MessageBusService:Publish(
		ToastNotificationProtocolConstants.MESSAGE_DISPLAY_TOAST_NOTIF,
		ResumeNotification.buildToastNotification(classifyRtnDetail)
	)
end

local function sendResumeNotificationClick(actionParams, isInExperience: boolean, destination: string, placeId: number?)
	local v = {
		type = "creator_agent_resume",
		kind = actionParams.kind,
		destination = destination,
		isInExperience = isInExperience and "true" or "false",
	}
	sendBuildExperienceEvent("NOTIFICATION_CLICK", {
		universeId = actionParams.universeId,
		placeId = placeId,
		conversationId = actionParams.sessionId,
	}, v)
end

local function routeToBuildChat(actionParams, isInExperience: boolean, isBuildModeActive: boolean)
	if isInExperience and isBuildModeActive then
		local currentExperienceProject = getCurrentExperienceProject()
		if actionParams.universeId ~= nil and currentExperienceProject.universeId == actionParams.universeId then
			if FFlagBuildExperienceHomeTelemetry then
				sendResumeNotificationClick(
					actionParams,
					isInExperience,
					"build_sheet",
					currentExperienceProject.placeId
				)
			end
			local playButtonStore = GetPlayButtonStore()
			playButtonStore.setResumeTarget({
				universeId = actionParams.universeId,
				placeId = currentExperienceProject.placeId,
				sessionId = actionParams.sessionId,
			})
			playButtonStore.setIsActive(true)
			return
		end
	end

	if FFlagBuildExperienceHomeTelemetry then
		sendResumeNotificationClick(actionParams, isInExperience, "deep_link", nil)
	end
	openDeepLink(ResumeNotification.getResumeDeepLink(actionParams), isInExperience)
end

local function BuildEventReceiver(data)
	local creatorAgentResumeStore = GetCreatorAgentResumeStore()
	local robloxEventReceiver = React.useMemo(function()
		return data.RobloxEventReceiver or RealtimeDelivery.RobloxEventReceiver.new(NotificationService)
	end, { data.RobloxEventReceiver })

	local isInExperience = data.isInExperience == true
	local isBuildModeActive = data.isBuildModeActive == true

	if FFlagBuildExperienceLibraryAppTheme then
		useReportAppThemeToBuildLaunch(not isInExperience)
	end

	React.useEffect(function()
		return if PlaytestRejoin ~= nil and not isInExperience then PlaytestRejoin.listen() else nil
	end, { isInExperience })

	if FFlagBuildAdUpsell then
		React.useEffect(function()
			return AdsCampaignNotification.connect(LifecycleEvents, function(p)
				openDeepLink(p, isInExperience)
			end, function(p)
				default:dismissNotification(p)
			end)
		end, { isInExperience })
	end

	React.useEffect(function()
		local connection = robloxEventReceiver:observeEvent(ResumeNotification.CapRtnNamespace, function(p)
			local classifyRtnDetail = ResumeNotification.classifyRtnDetail(p)
			if classifyRtnDetail == nil then
				return
			end

			local activeTarget = creatorAgentResumeStore.getActiveTarget(false)
			if ResumeNotification.targetMatchesNotification(activeTarget, classifyRtnDetail) then
				return
			end
			publishToast(classifyRtnDetail) -- inferred equivalent call
		end)

		return function()
			disconnect(connection) -- inferred equivalent call
		end
	end, { robloxEventReceiver, creatorAgentResumeStore })

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			ResumeNotification.NotificationType,
			function(data)
				if
					typeof(data) ~= "table"
					or data.userActionType ~= "click"
					or typeof(data.visualItem) ~= "table"
					or data.visualItem.eventName ~= ResumeNotification.ResumeEventName
					or typeof(data.notificationData) ~= "table"
				then
					return
				end

				local actionParams = decodeActionParams(data)
				if actionParams == nil then
					return
				end

				default:dismissNotification(data.notificationData.id)
				routeToBuildChat(actionParams, isInExperience, isBuildModeActive)
			end
		)

		return function()
			callback()
		end
	end, { isInExperience, isBuildModeActive })

	return nil
end

return BuildEventReceiver