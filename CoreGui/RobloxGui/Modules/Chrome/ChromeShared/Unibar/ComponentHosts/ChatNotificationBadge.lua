local CorePackages = game:GetService("CorePackages")
local TextChatService = game:GetService("TextChatService")
local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)
local GetGlobalChatTooltipStore = ExpChat.Stores.GetGlobalChatTooltipStore
local GetChatTooltipStore = ExpChat.Stores.GetChatTooltipStore
local GetChatStatusStore = ExpChat.Stores.GetChatStatusStore
local isUserChatEnabled = ExpChat.isUserChatEnabled

local ExpChatShared = require(CorePackages.Workspace.Packages.ExpChatShared)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore

local SocialExperiments = require(CorePackages.Workspace.Packages.SocialExperiments)
local ExpChatPresetChatBadgeFTUXExperimentation = SocialExperiments.ExpChatPresetChatBadgeFTUXExperimentation

local FFlagExpChatPresetChatBadgeExperimentCleanup = require(CorePackages.Workspace.Packages.SharedFlags).FFlagExpChatPresetChatBadgeExperimentCleanup

local defineFastFlag = game:DefineFastFlag("ExpChatShowPresetTooltipToNonAgeChecked2", false)

local Chrome = require(CorePackages.Workspace.Packages.Chrome)

local function ChatNotificationBadge(props)
	local iconHostProps = props.iconHostProps
	local isChat = iconHostProps.integration.id == "chat"

	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	local flag = chatWindowConfiguration == nil
		or chatWindowConfiguration.HorizontalAlignment == Enum.HorizontalAlignment.Left
			and chatWindowConfiguration.VerticalAlignment == Enum.VerticalAlignment.Top
	local v, signalState
	local v2 = false
	if FFlagExpChatUseUnifiedTooltipStore then
		local chatTooltipStore = GetChatTooltipStore(false)
		signalState = SignalsReact.useSignalState(chatTooltipStore.getIsChatWindowOpen)
		local signalState2 = SignalsReact.useSignalState(chatTooltipStore.getActiveTooltipKey)
		local signalState3 = SignalsReact.useSignalState(chatTooltipStore.getIsChatInputBarVisible)
		local signalState4 = SignalsReact.useSignalState(chatTooltipStore.getIsScreenWideEnough)
		local v3 = isChat and signalState4 and flag
		local v4 = signalState2 == "GlobalChatTooltip" and v3
		v2 = FFlagExpChatPresetChatEnabled and signalState2 == "PresetChatTooltip" and v3

		React.useEffect(
			function()
				if not isChat then
					return
				end

				local v
				if defineFastFlag then
					v = v2 and (signalState3 or signalState)
				else
					v = v2 and signalState3
				end

				chatTooltipStore.setShouldShow("GlobalChatTooltip", v4 and signalState)
				if FFlagExpChatPresetChatEnabled then
					chatTooltipStore.setShouldShow("PresetChatTooltip", v)
				end
			end,
			{
				isChat,
				v4,
				v2,
				signalState3,
				signalState,
				chatTooltipStore.setShouldShow,
			}
		)

		v = v4 or v2
	else
		local globalChatTooltipStore = GetGlobalChatTooltipStore(false)
		local chatStatusStore = GetChatStatusStore(false)

		signalState = SignalsReact.useSignalState(globalChatTooltipStore.getIsChatWindowOpen)
		local signalState2 = SignalsReact.useSignalState(chatStatusStore.getChatStatus)
		local userChatEnabled = isUserChatEnabled(signalState2)
		local signalState3 = SignalsReact.useSignalState(globalChatTooltipStore.getIsGlobalChatTooltipDismissed)
		local signalState4 = SignalsReact.useSignalState(globalChatTooltipStore.getIsGlobalChatTooltipEligible)
		local signalState5 = SignalsReact.useSignalState(globalChatTooltipStore.getIsScreenWideEnough)

		local state, setState = React.useState(false)
		React.useEffect(function()
			if not GetFFlagTextChatEnableUniverseChatTabs() then
				return
			end

			if TextChatService:HasAllocatedUniverseChatContext("global") then
				setState(true)
			end

			local universeChatChannelAllocatedConnection = TextChatService.UniverseChatChannelAllocated:Connect(function(kind: string)
				if kind == "global" then
					setState(true)
				end
			end)

			return function()
				universeChatChannelAllocatedConnection:Disconnect()
			end
		end, {})

		v = isChat and userChatEnabled and signalState4 and state and flag and signalState5 and not signalState3

		local setShouldShowGlobalChatTooltip = globalChatTooltipStore.setShouldShowGlobalChatTooltip
		React.useEffect(function()
			if isChat then
				setShouldShowGlobalChatTooltip(v and signalState)
			end
		end, { isChat, v, signalState, setShouldShowGlobalChatTooltip })
	end

	local state, setState = React.useState(false)
	React.useEffect(function()
		if v and signalState then
			setState(true)
		end
	end, { v, signalState })

	local v3 = v and not state

	if FFlagExpChatPresetChatBadgeExperimentCleanup then
		local v4 = v3 and v2 and not signalState

		React.useEffect(function()
			if not v4 or not ExpChatPresetChatBadgeFTUXExperimentation.isExperimentEnabled then
				return
			end

			ExpChatPresetChatBadgeFTUXExperimentation.logExposure()
		end, { v4 })
	end

	local clone = table.clone(iconHostProps)
	if v3 and (not v2 or ExpChatPresetChatBadgeFTUXExperimentation.getShouldShowPresetChatIconBadge()) then
		clone.minBadgeCount = 1
	end

	return React.createElement(props.NotificationBadge, clone)
end

return ChatNotificationBadge