local Package = script.Parent.Parent

local React = require(Package.React)
local Signals = require(Package.Signals)
local TextChannelWindowAnalytics = require(script.Parent.TextChannelWindowAnalytics)
local textChannelWindowPerfTracker = require(Package.ChatUIPrimitives).Telemetry.TextChannelWindowPerfTracker

local fFlagExpChatMessageListInlineMetrics = require(Package.ChatUIPrimitives).Flags.FFlagExpChatMessageListInlineMetrics
local ChatApp = require(script.Parent.ChatApp)
local Message = require(script.Parent.Message)
local mountToTargetInstance = require(script.Parent.mountToTargetInstance)
local useTextChannelWindowProps = require(script.Parent.useTextChannelWindowProps)
local useLocalUserInTextChannel = require(script.Parent.useLocalUserInTextChannel)
local useAvailabilitySystemMessage = require(script.Parent.useAvailabilitySystemMessage)
local ChatAvailabilityContext = require(script.Parent.ChatAvailabilityContext)
local MessageWriterContext = require(script.Parent.MessageWriterContext)
local createChannelMessagesStore = require(script.Parent.createChannelMessagesStore)
local TextChatServiceBridge = require(script.Parent.TextChatServiceBridge)
local useWelcomeSystemMessage = require(script.Parent.useWelcomeSystemMessage)
local useSummarySystemMessage = require(script.Parent.useSummarySystemMessage)
local thirdPartySummaryEligibility = require(script.Parent.thirdPartySummaryEligibility)
local ExpChatMessageHistoryExperimentation = require(Package.SocialExperiments).ExpChatMessageHistoryExperimentation

local FFlagExpChatTextChannelWindowHistoryReplay = require(script.Parent.Flags.FFlagExpChatTextChannelWindowHistoryReplay)

local TextChatService = game:GetService("TextChatService")
local useLocalUserChatAvailability = ChatAvailabilityContext.useLocalUserChatAvailability

local signal = Signals.createSignal({})

local function getWindowName(textChannelWindow) -- 2 equivalent calls inferred from this helper
	return textChannelWindow.Name
end

local function getTargetName(textChannelWindow) -- 2 equivalent calls inferred from this helper
	local target = textChannelWindow.Target
	if target and target:IsA("TextChannel") then
		return target.Name
	end
	return nil
end

local function TextChannelWindowRoot(props)
	local textChannelWindowProps = useTextChannelWindowProps(props.textChannelWindow)
	local target = textChannelWindowProps.target
	local localUserInTextChannel = useLocalUserInTextChannel(target, props.localUserId)

	local channelState = target == nil and "no-channel" or not localUserInTextChannel and "not-member" or "member"

	local targetChannel = if channelState == "member" then target else nil
	local localUserChatAvailability = useLocalUserChatAvailability()

	local messagesSignal = React.useMemo(function()
		if targetChannel then
			return props.getChannelMessages(targetChannel)
		end
		return signal
	end, { targetChannel, props.getChannelMessages, signal })

	useAvailabilitySystemMessage(localUserChatAvailability, target)
	useWelcomeSystemMessage(targetChannel, props.localUserId)
	useSummarySystemMessage(targetChannel, props.getIsEligibleForSummary)

	local windowName = getWindowName(props.textChannelWindow) -- inferred equivalent call

	local ref = React.useRef(false)
	local loadStartTime = props.loadStartTime
	React.useEffect(function()
		if not ref.current then
			ref.current = true
			textChannelWindowPerfTracker.finishMountTTI(windowName)
			if TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled() and loadStartTime then
				local elapsed = os.clock() - loadStartTime
				TextChatService:SendExpChatLoadSuccess(elapsed, nil, "text_channel_window", windowName)
			end
		end
	end, { windowName, loadStartTime })

	local ref2 = React.useRef({})
	React.useEffect(function()
		if
			not TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled()
			or not TextChannelWindowAnalytics.getFFlagExpChatUseUpdatedMessageRendered()
		then
			return
		end
		local effect = Signals.createEffect(function(p)
			local result = messagesSignal(p)
			for _, v in result do
				local messageId = v.messageId
				if messageId and not ref2.current[messageId] then
					ref2.current[messageId] = true
					if TextChannelWindowAnalytics.shouldSendMessageRenderedTelemetry() then
						local textChatMessageInstance = v.textChatMessageInstance
						if textChatMessageInstance then
							if game:GetEngineFeature("ExpChatGlobalChatEngineTelemetryEnabled") then
								TextChatService:SendExpChatMessageClientRendered(
									textChatMessageInstance,
									"text_channel_window",
									-1,
									windowName
								)
							else
								TextChatService:SendExpChatMessageClientRendered(
									textChatMessageInstance,
									"text_channel_window"
								)
							end
						end
					end
				end
			end
		end)
		return effect
	end, { messagesSignal, windowName })

	return React.createElement(ChatApp, {
		messagesSignal = messagesSignal,
		localUserId = props.localUserId,
		targetChannel = targetChannel,
		channelState = channelState,
		canLocalUserChat = localUserChatAvailability.canChat,
		backgroundColor = textChannelWindowProps.backgroundColor,
		fontFace = textChannelWindowProps.fontOverride,
		windowName = windowName,
		windowInstance = props.textChannelWindow,
		showAvatars = if fFlagExpChatMessageListInlineMetrics then textChannelWindowProps.showAvatars else nil,
	})
end

local TextChannelWindowErrorBoundary = React.Component:extend("TextChannelWindowErrorBoundary")

function TextChannelWindowErrorBoundary:init()
	self.state = { hasError = false }
end

function TextChannelWindowErrorBoundary:getDerivedStateFromError()
	return { hasError = true }
end
function TextChannelWindowErrorBoundary:componentDidCatch(_, _) end

function TextChannelWindowErrorBoundary:render()
	if self.state.hasError then
		return nil
	end
	return self.props.children
end

local function onScriptError(_: string, _: string?, _) end

local dict = {}

local valuesByKey = {}
local flag = false

local function start()
	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end
	local userId = tostring(localPlayer.UserId)

	local function canLocalUserChat() -- 4 equivalent calls inferred from this helper
		return ChatAvailabilityContext.resolve(localPlayer.ChatAvailabilityStatus).canChat
	end

	local channelMessagesStore = if FFlagExpChatTextChannelWindowHistoryReplay
		then createChannelMessagesStore({
			getHistoryArm = function()
				return ExpChatMessageHistoryExperimentation.getHistoryArm(canLocalUserChat()) -- inferred equivalent call
			end,
			logHistoryExposure = function()
				ExpChatMessageHistoryExperimentation.logExposure(canLocalUserChat()) -- inferred equivalent call
			end,
		})
		else createChannelMessagesStore()

	local result = thirdPartySummaryEligibility.create(userId)

	local function flushWindowStatus(p)
		if not TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled() then
			return
		end
		local value = valuesByKey[p]
		if value then
			local elapsed = os.clock() - value.lastChangeTime
			local sum = value.openDuration + (if value.isOpen then elapsed else 0)
			local sum2 = value.closedDuration + (if not value.isOpen then elapsed else 0)
			TextChatService:SendExpChatWindowStatusChange(
				sum2,
				sum,
				0,
				0,
				"text_channel_window",
				p.Name
			)
			valuesByKey[p] = nil
		end
	end

	local function onRemoved(textChannelWindow) -- 1 equivalent call inferred from this helper
		local fn = dict[textChannelWindow]
		if fn then
			local target = textChannelWindow.Target
			local name = if target and target:IsA("TextChannel") then target.Name else nil
			if name then
				textChannelWindowPerfTracker.cancelForChannel(name)
			end
			flushWindowStatus(textChannelWindow)
			fn()
			dict[textChannelWindow] = nil
		end
	end

	local function onAdded(textChannelWindow)
		local function upsertMessage(message)
			local target = textChannelWindow.Target
			if target and target:IsA("TextChannel") then
				channelMessagesStore.upsertMessage(target, message)
			end
		end

		local function removeMessage(message: string)
			local target = textChannelWindow.Target
			if target and target:IsA("TextChannel") then
				channelMessagesStore.removeMessage(target, message)
			end
		end

		local now = if TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled() then os.clock() else nil

		local element = React.createElement(TextChannelWindowErrorBoundary, nil, {
			inner = React.createElement(
				MessageWriterContext.Provider,
				{ upsertMessage = upsertMessage, removeMessage = removeMessage },
				{
					availability = React.createElement(
						ChatAvailabilityContext.Provider,
						{ subjectPlayer = localPlayer },
						{
							root = React.createElement(TextChannelWindowRoot, {
								localUserId = userId,
								textChannelWindow = textChannelWindow,
								getChannelMessages = channelMessagesStore.getMessagesForChannel,
								getIsEligibleForSummary = result.getIsEligible,
								loadStartTime = now,
							}),
						}
					),
				}
			),
		})

		textChannelWindowPerfTracker.startMountTTI(getWindowName(textChannelWindow)) -- inferred equivalent call

		local result2 = mountToTargetInstance(textChannelWindow, element)
		if result2 then
			dict[textChannelWindow] = result2
			local targetName = getTargetName(textChannelWindow) -- inferred equivalent call
			TextChannelWindowAnalytics.emit(TextChannelWindowAnalytics.Counters.Mount, {
				result = "success",
				has_target = targetName ~= nil,
				target_text_channel_category = TextChannelWindowAnalytics.getChannelCategory(targetName),
			})
		else
			local targetName = getTargetName(textChannelWindow) -- inferred equivalent call
			TextChannelWindowAnalytics.emit(TextChannelWindowAnalytics.Counters.Mount, {
				result = "failed",
				has_target = targetName ~= nil,
				target_text_channel_category = TextChannelWindowAnalytics.getChannelCategory(targetName),
			})
		end

		if TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled() then
			local isRendering = textChannelWindow.IsRendering == true
			valuesByKey[textChannelWindow] = {
				isOpen = isRendering,
				lastChangeTime = os.clock(),
				openDuration = 0,
				closedDuration = 0,
			}
			textChannelWindow:GetPropertyChangedSignal("IsRendering"):Connect(function()
				local value = valuesByKey[textChannelWindow]
				if value then
					local now = os.clock()
					local elapsed = now - value.lastChangeTime
					local isRendering = textChannelWindow.IsRendering == true
					valuesByKey[textChannelWindow] = {
						isOpen = isRendering,
						lastChangeTime = now,
						openDuration = value.openDuration + (if value.isOpen then elapsed else 0),
						closedDuration = value.closedDuration + (if not value.isOpen then elapsed else 0),
					}
				end
			end)
		end

		textChannelWindow.AncestryChanged:Connect(function()
			if not textChannelWindow:IsDescendantOf(game) then
				onRemoved(textChannelWindow) -- inferred equivalent call
			end
		end)
	end

	if not flag then
		flag = true
		game:GetService("ScriptContext").Error:Connect(onScriptError)
	end

	local TextChatService2 = game:GetService("TextChatService")
	if FFlagExpChatTextChannelWindowHistoryReplay then
		local function whenCanChat(callback)
			if canLocalUserChat() then -- inferred equivalent call
				callback()
				return
			end
			local chatAvailabilityStatusChangedConnection
			chatAvailabilityStatusChangedConnection = localPlayer:GetPropertyChangedSignal("ChatAvailabilityStatus")
				:Connect(function()
					if canLocalUserChat() then -- inferred equivalent call
						chatAvailabilityStatusChangedConnection:Disconnect()
						callback()
					end
				end)
		end

		TextChatServiceBridge(TextChatService2, userId, channelMessagesStore, { whenCanChat = whenCanChat })
	else
		TextChatServiceBridge(TextChatService2, userId, channelMessagesStore)
	end

	for _, textChannelWindow in TextChatService2:GetTextChannelWindows() do
		onAdded(textChannelWindow)
	end
	TextChatService2.TextChannelWindowAdded:Connect(onAdded)
	TextChatService2.TextChannelWindowRemoved:Connect(onRemoved)

	if TextChannelWindowAnalytics.getFFlagExpChatTelemetryEnabled() then
		Players.PlayerRemoving:Connect(function(player)
			if player == localPlayer then
				for k in valuesByKey do
					flushWindowStatus(k)
				end
			end
		end)
	end
end

return {
	start = start,
	_onScriptError = onScriptError,
	_TextChannelWindowErrorBoundary = TextChannelWindowErrorBoundary,
}