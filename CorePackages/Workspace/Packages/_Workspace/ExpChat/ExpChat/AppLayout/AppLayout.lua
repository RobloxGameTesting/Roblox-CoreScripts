local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local FocusUtils = require(parent.Chrome).FocusUtils
local Otter = require(parent.Otter)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Roact = require(parent.Roact)
local Signals = require(parent.Signals)
local tutils = require(parent.tutils)
local SocialUpsell = require(parent.SocialUpsell)
local createEffect = Signals.createEffect
local SharedFlags = require(parent.SharedFlags)
local ExpChatShared = require(parent.ExpChatShared)
local UIBlox = require(parent.UIBlox)
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local CursorProvider = UIBlox.App.SelectionCursor.CursorProvider
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider

local Foundation = require(parent.Foundation)
local ChatInput = require(ExpChat.ChatInput)
local ChatWindow = require(ExpChat.ChatWindow)
local ChannelBar = require(ExpChat.ChannelBar)
local Config = require(ExpChat.Config)
local EnableChatButton = require(ExpChat.EnableChatButton)
local FriendsChatMain = require(parent.FriendsChat.FriendsChatMain)
local ChatPlatformProvider = require(ExpChat.ChatPlatform.ChatPlatformProvider)
local FriendsChatDependencyBridge = require(ExpChat.FriendsChatDependencyBridge)
local GetFriendsChatRealtimeStore = require(parent.FriendsChat.GetFriendsChatRealtimeStore)
local PresetChatTray = require(ExpChat.PresetChat.PresetChatTray)
local PresetChatButton = require(ExpChat.PresetChat.PresetChatButton)
local PresetChatFlyOut = require(ExpChat.PresetChat.PresetChatFlyOut)
local PresetChatGate = require(ExpChat.PresetChat.PresetChatGate)
local Constants = require(ExpChat.PresetChat.Constants)
local ChatWindowLayoutRules = require(script.Parent.ChatWindowLayoutRules)
local ChatWindowLayoutCounters = require(script.Parent.ChatWindowLayoutCounters)
local resolveChatWindowLayout = require(script.Parent.resolveChatWindowLayout)
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface
local Display = require(parent.Display)

local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local GetChatLayoutStore = require(ExpChat.Stores.GetChatLayoutStore)
local Timer = require(ExpChat.Timer)
local SpatialUI = require(ExpChat.SpatialUI)
local ClientSettingsUtility = require(ExpChat.ClientSettings.ClientSettingsUtility)
local canPlatformEnableChat = require(ExpChat.canPlatformEnableChat)
local isChatRegionLocked = require(ExpChat.isChatRegionLocked)
local showChatEnabledUI = require(ExpChat.showChatEnabledUI)

local appChat = parent.AppChat
local GetConversationMessageStore = require(appChat.GetConversationMessageStore)
local GetConversationMessageListStore = require(appChat.GetConversationMessageListStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)

local getFFlagExpChatConditionallyMountAppLayout = require(ExpChat.Flags.getFFlagExpChatConditionallyMountAppLayout)
local FFlagExpChatEnableV2ChatWindow = require(ExpChat.Flags.FFlagExpChatEnableV2ChatWindow)
local FFlagExpChatKeepV2PoolMounted = require(ExpChat.Flags.FFlagExpChatKeepV2PoolMounted)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatCenterMobilePresetButton = require(ExpChat.Flags.FFlagExpChatCenterMobilePresetButton)
local FFlagExpChatPresetFullWidthButtonFixes = require(ExpChat.Flags.FFlagExpChatPresetFullWidthButtonFixes)
local FFlagExpChatPresetChatSendEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatSendEnabled
local FFlagExpChatUniverseChatPresetEnabled = require(ExpChat.Flags.FFlagExpChatUniverseChatPresetEnabled)
local FFlagExpChatPresetButtonGlobalTabFix = require(ExpChat.Flags.FFlagExpChatPresetButtonGlobalTabFix)
local FFlagExpChatPresetChatGamepadEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatGamepadEnabled)
local FFlagLuaSupportMicroGamepadPreferredInput = SharedFlags.FFlagLuaSupportMicroGamepadPreferredInput
local FFlagDebugForceEnableChatButtonOn = require(ExpChat.Flags.FFlagDebugForceEnableChatButtonOn)
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagExpChatTabShortcutNav = SharedFlags.FFlagExpChatTabShortcutNav
local FFlagExpChatGenericChatFocus = require(ExpChat.Flags.FFlagExpChatGenericChatFocus)
local FocusNavigationExperiment = require(ExpChat.ShortcutNav.FocusNavigationExperiment)
local InputType = require(parent.InputType)
local FFlagExpChatNewInputBar = require(ExpChat.Flags.FFlagExpChatNewInputBar)
local defineFastFlag = game:DefineFastFlag("ExpChatPresetButtonOldInputBarV2", false)
local defineFastFlag2 = game:DefineFastFlag("ExpChatPresetFixChatHotkey", false)
local defineFastFlag3 = game:DefineFastFlag("ExpChatFixTopPaddingColor", false)
local defineFastFlag4 = game:DefineFastFlag("ExpChatPresetChatFixesEnabled", false)
local FFlagDebugFriendsChat = require(parent.FriendsChat.FFlagDebugFriendsChat)
local FFlagDebugExpChatPerf = require(ExpChat.Flags.FFlagDebugExpChatPerf)
local FStringDebugFriendsChatConversationId = require(parent.FriendsChat.FStringDebugFriendsChatConversationId)

local manuallyInvokeAmpUpsell = SocialUpsell.Utils.manuallyInvokeAmpUpsell
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local getFFlagExpChatTriggerWindowStatusEvent = require(ExpChat.Flags.getFFlagExpChatTriggerWindowStatusEvent)
local FFlagExpChatWindowStatusEventFixes = require(ExpChat.Flags.FFlagExpChatWindowStatusEventFixes)
local FFlagExpChatClearStaleSelectionOnClose = require(ExpChat.Flags.FFlagExpChatClearStaleSelectionOnClose)
local FFlagExpChatWindowLayoutRules = require(ExpChat.Flags.FFlagExpChatWindowLayoutRules)

local v = if isInExperienceUIVREnabled
	then {
		DEFAULT = UDim2.fromScale(0.95, 0.94),
		WITH_CHANNEL_BAR = UDim2.fromScale(0.95, 0.78),
		WITH_CHATINPUT_BAR = UDim2.fromScale(0.95, 0.76),
		WITH_CHANNEL_CHATINPUT_BAR = UDim2.fromScale(0.95, 0.6098),
	}
	else nil

local GetFocusNavigationStore = require(ExpChat.Stores.GetFocusNavigationStore)
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetChatWindowStatusStore = require(ExpChat.Stores.GetChatWindowStatusStore)

local function PresetChatInputRow(props)
	local buttonWidth = if props.showEnableChatButton then Config.PresetChat.ButtonWidth else 47
	local v
	if props.showEnableChatButton then
		v = Foundation.Enums.InputSize.Small
	else
		v = Foundation.Enums.InputSize.Medium
	end
	local xOffset = if props.showEnableChatButton then 5 else 3

	if FFlagExpChatPresetButtonGlobalTabFix and props.isPresetButtonHidden then
		buttonWidth = 0
	end

	return Roact.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		Visible = props.isChatInputBarVisible or props.showEnableChatButton,
		ZIndex = 2,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 0),
		}),
		PresetButton = Roact.createElement(
			"Frame",
			{
				BackgroundColor3 = props.backgroundColor3,
				BackgroundTransparency = props.transparencyValue:map(function(value: number)
					return props.backgroundTransparency + value * (1 - props.backgroundTransparency)
				end),
				BorderSizePixel = 0,
				ClipsDescendants = false,
				LayoutOrder = 1,
				Size = UDim2.new(0, buttonWidth, 1, 0),
				Visible = if defineFastFlag4 then props.isChatWindowVisible or props.isChatInputBarVisible else nil,
			},
			{
				ButtonOrFlyOut = Roact.createElement("CanvasGroup", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(
						0.5,
						xOffset,
						0.5,
						if defineFastFlag4 then 0 else -1
					),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					GroupTransparency = props.transparencyValue,
				}, {
					Content = if FFlagExpChatPresetButtonGlobalTabFix and props.isPresetButtonHidden then nil
						elseif props.presetLayoutMode == Constants.LayoutMode.Tray
						then Roact.createElement(PresetChatButton, {
							size = v,
							isCircular = false,
							addTopPadding =
								if FFlagExpChatCenterMobilePresetButton then props.isChatWindowVisible else nil,
						})
						else Roact.createElement(PresetChatFlyOut, {
							addTopPadding = props.isChatWindowVisible,
							textChannel = props.targetTextChannel,
							buttonSize = v,
							buttonIsCircular = false,
							onSendChat = props.onSendChat,
							onSendGlobalChat = props.onSendGlobalChat,
						}),
				}),
			}
		),
		FillArea = Roact.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Size = UDim2.new(1, -buttonWidth, 0, 0),
		}, {
			EnableChatButton = if props.showEnableChatButton
				then Roact.createElement(EnableChatButton, {
					chatWindowSettings = props.chatWindowSettings,
					transparencyValue = props.transparencyValue,
					addTopPadding = props.isChatWindowVisible,
					onHovered = props.onHovered,
					onUnhovered = props.onUnhovered,
					isSpatialUIEnabled = props.isSpatialUIEnabled,
					visible = props.isChatWindowVisible or props.isChatInputBarVisible,
					onActivated = props.onEnableChatActivated,
				})
				else nil,

			InputBar = if defineFastFlag2 or props.isChatInputBarVisible
				then Roact.createElement(ChatInput, {
					addTopPadding = props.isChatWindowVisible,
					onSendChat = props.onSendChat,
					onSendGlobalChat = props.onSendGlobalChat,
					transparencyValue = props.transparencyValue,
					canLocalUserChat = props.canLocalUserChat,
					resetTargetChannel = props.resetTargetChannel,
					visible = props.isChatInputBarVisible,
					onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
					onAbsolutePositionChanged = props.onAbsolutePositionChanged,
					chatWindowSettings = props.chatWindowSettings,
					isChannelBarVisible = props.isChannelBarVisible,
					isSpatialUIEnabled = props.isSpatialUIEnabled,
				})
				else nil,
		}),
	})
end

local AppLayout = Roact.PureComponent:extend("AppLayout")
AppLayout.defaultProps = {
	addTopPadding = true,
	canLocalUserChat = false,
	isChatInputBarVisible = true,
	isChatWindowVisible = true,
	isChannelBarVisible = false,
	renderingFriends = false,
	isExperienceChatRendered = true,
	LayoutOrder = 1,
	mutedUserIds = nil,
	onSendChat = nil,
	onSendGlobalChat = nil,
	textTimer = Timer.new(Config.ChatWindowTextFadeOutTime),
	timer = Timer.new(Config.ChatWindowBackgroundFadeOutTime),
	isSpatialUIEnabled = false,
	canPlatformEnableChat = canPlatformEnableChat,
}

local options = {
	frequency = 1.25,
	dampingRatio = 1,
}

function AppLayout:init()
	self.state = {}

	self.debugContainerRef = if FFlagDebugFriendsChat then Roact.createRef() else nil

	function self.setChatContainerRef(chatContainerRef)
		if FFlagDebugFriendsChat and self.debugContainerRef then
			self.debugContainerRef.current = chatContainerRef
		end
		if FFlagExpChatTabShortcutNav or FFlagExpChatGenericChatFocus then
			GetFocusNavigationStore(false).setChatRoot(chatContainerRef)
		end
	end

	if FFlagDebugFriendsChat or FFlagDebugExpChatPerf then
		self.debugInjectionThread = nil
		self.debugKeybindConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end
			if input.KeyCode == Enum.KeyCode.K and input:IsModifierKeyDown(Enum.ModifierKey.Ctrl) then
				self:debugInjectFakeMessages()
			elseif FFlagDebugFriendsChat and input.KeyCode == Enum.KeyCode.BackSlash then
				self:debugSeedFocusNavigation()
			end
		end)
	end

	self.transparencyValue, self.updateBackgroundTransparency = Roact.createBinding(0)
	self.backgroundTransparencyMotor = Otter.createSingleMotor(0)
	self.backgroundTransparencyMotor:onStep(self.updateBackgroundTransparency)

	self.textTransparencyValue, self.updateTextTransparencyValue = Roact.createBinding(0)
	self.textTransparencyMotor = Otter.createSingleMotor(0)
	self.textTransparencyMotor:onStep(self.updateTextTransparencyValue)

	local transparencyStore = GetTransparencyStore(false)
	if getFFlagExpChatTriggerWindowStatusEvent() then
		self.ChatWindowStatusStore = GetChatWindowStatusStore(false)
	else
		self.ChatWindowStatusStore = nil
	end

	if FFlagExpChatWindowStatusEventFixes then
		local currentChatWindowState = self.ChatWindowStatusStore.getCurrentChatWindowState(false)
		if currentChatWindowState ~= "unknown" then
			self.lastTrackedChatVisible = currentChatWindowState ~= "closed"
		else
			self.lastTrackedChatVisible = nil
		end
	elseif getFFlagExpChatTriggerWindowStatusEvent() then
		self.localPlayerLeavingConnection = Players.PlayerRemoving:Connect(function(player)
			if player == Players.LocalPlayer then
				self.ChatWindowStatusStore.setPreviousChatWindowState(
					self.ChatWindowStatusStore.getCurrentChatWindowState(false)
				)
				local durationUpdates = self.ChatWindowStatusStore.getDurationUpdates(false)
				TextChatService:SendExpChatWindowStatusChange(
					durationUpdates.closedDuration,
					durationUpdates.openDuration,
					durationUpdates.backgroundIdleDuration,
					durationUpdates.textIdleDuration
				)
			end
		end)
	end

	if FFlagExpChatUseChatConfigStore then
		self.ChatConfigurationStore = GetChatConfigurationStore(false)
	end

	function self.isChatSurfaceVisibleForStatusTracking()
		return self.props.isChatWindowVisible or self.props.isChatInputBarVisible
	end

	function self.stampOpenForStatusTrackingIfNeeded()
		if
			FFlagExpChatWindowStatusEventFixes
			and self:isChatSurfaceVisibleForStatusTracking()
			and self.ChatWindowStatusStore.getCurrentChatWindowState(false) ~= "open"
		then
			self.ChatWindowStatusStore.setOpenTimerStarted(os.clock())
		end
	end

	function self.stampBackgroundIdleForStatusTrackingIfNeeded()
		if
			FFlagExpChatWindowStatusEventFixes
			and self:isChatSurfaceVisibleForStatusTracking()
			and self.ChatWindowStatusStore.getCurrentChatWindowState(false) == "textIdle"
		then
			self.ChatWindowStatusStore.setBackgroundTimerStarted(os.clock())
		end
	end

	function self.resetBackgroundTransparency()
		local isFocused = transparencyStore.getIsFocused(false)

		self.backgroundTransparencyMotor:setGoal(Otter.instant(0))
		self.props.timer:stop()
		self:stampOpenForStatusTrackingIfNeeded()
		if isFocused == false and self.props.isSpatialUIEnabled == false then
			if FFlagExpChatWindowStatusEventFixes and not self:isChatSurfaceVisibleForStatusTracking() then
				return
			end
			self.props.timer:start():andThen(function()
				if FFlagExpChatWindowStatusEventFixes then
					if self:isChatSurfaceVisibleForStatusTracking() then
						self.ChatWindowStatusStore.setBackgroundTimerStarted(os.clock())
					end
				elseif getFFlagExpChatTriggerWindowStatusEvent() then
					self.ChatWindowStatusStore.setBackgroundTimerStarted(os.clock())
				end
				self.backgroundTransparencyMotor:setGoal(Otter.spring(1, options))
			end)
		end
	end

	function self.resetTextTransparency()
		local isFocused = transparencyStore.getIsFocused(false)

		self.textTransparencyMotor:setGoal(Otter.instant(0))
		self.props.textTimer:stop()
		self:stampBackgroundIdleForStatusTrackingIfNeeded()
		if isFocused == false then
			if FFlagExpChatWindowStatusEventFixes and not self:isChatSurfaceVisibleForStatusTracking() then
				return
			end
			self.props.textTimer:start():andThen(function()
				if FFlagExpChatWindowStatusEventFixes then
					if self:isChatSurfaceVisibleForStatusTracking() then
						self.ChatWindowStatusStore.setTextTimerStarted(os.clock())
					end
				elseif getFFlagExpChatTriggerWindowStatusEvent() then
					self.ChatWindowStatusStore.setTextTimerStarted(os.clock())
				end
				self.textTransparencyMotor:setGoal(Otter.spring(1, options))
			end)
		end
	end
	self.disposeBackgroundEffect = createEffect(function(p)
		local _lastActivity = transparencyStore.getLastActivity(p)
		self.resetBackgroundTransparency()
		self.resetTextTransparency()
	end)

	self.disposeTextEffect = createEffect(function(p)
		local _lastMessageActivity = transparencyStore.getLastMessageActivity(p)
		self.resetTextTransparency()
	end)

	self.disposeChatStatusEffect = createEffect(function(p)
		local chatStatusStore = GetChatStatusStore(p)
		local chatStatus = chatStatusStore.getChatStatus(p)

		self:setState({ chatStatus = chatStatus })
	end)

	if FFlagExpChatPresetChatEnabled then
		self.disposePresetFlyOutAvailableEffect = createEffect(function(p)
			local presetChatStore = GetPresetChatStore(p)
			local isEnabled = presetChatStore.getIsEnabled(p)
			local accessLevel = presetChatStore.getAccessLevel(p)
			local layoutModeOverride = presetChatStore.getLayoutModeOverride(p)

			local presetLayoutMode
			if layoutModeOverride == Constants.LayoutMode.Tray or layoutModeOverride == Constants.LayoutMode.FlyOut then
				presetLayoutMode = layoutModeOverride
			elseif
				FFlagExpChatPresetChatGamepadEnabled
				and (
					UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
					or FFlagLuaSupportMicroGamepadPreferredInput
						and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
				)
			then
				presetLayoutMode = Constants.LayoutMode.FlyOut
			elseif UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
				presetLayoutMode = Constants.LayoutMode.Tray
			else
				presetLayoutMode = Constants.LayoutMode.FlyOut
			end

			self:setState({
				isPresetFlyOutAvailable = isEnabled
					and FFlagExpChatPresetChatSendEnabled
					and accessLevel == Constants.AccessLevel.Enabled
					and (self.props.targetTextChannel ~= nil or FFlagExpChatUniverseChatPresetEnabled),

				isPresetChatAvailable = if FFlagExpChatPresetButtonGlobalTabFix
					then isEnabled and FFlagExpChatPresetChatSendEnabled and accessLevel == Constants.AccessLevel.Enabled
					else nil,

				presetLayoutMode = presetLayoutMode,
			})
		end)
	end

	function self.onAbsolutePositionChanged(guiObject, p)
		p.AbsolutePositionWrite = guiObject.AbsolutePosition
	end

	function self.onAbsoluteSizeChanged(guiObject, p)
		p.AbsoluteSizeWrite = guiObject.AbsoluteSize
	end

	function self.onChatFrameLayoutChanged(guiObject)
		if FFlagExpChatPresetChatEnabled then
			local chatWindowBottomY = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
			GetPresetChatStore(false).setChatWindowBottomY(chatWindowBottomY)
		end
		GetChatLayoutStore(false).setChatWindowWidth(guiObject.AbsoluteSize.X)
	end
	self.focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

	self.topBorderRef = Roact.createRef()
	function self.onContainerSelectionChanged(ancestor, _, instance, instance2)
		if instance2 == nil or not instance2:IsDescendantOf(ancestor) then
			GetFocusNavigationStore(false).unfocusChatInputBar()
			transparencyStore.clearWindowFocusInput()
		else
			transparencyStore.setWindowFocusInput()
			if instance2 == self.topBorderRef.current then
				if
					FFlagExpChatGenericChatFocus
					and InputType.getInputGroup(UserInputService:GetLastInputType()) ~= InputType.InputTypeConstants.Gamepad
				then
					if instance ~= nil and instance:IsDescendantOf(ancestor) then
						GuiService.SelectedCoreObject = instance
					else
						GuiService.SelectedCoreObject = nil
					end

					return
				end

				FocusUtils.FocusOnChrome(function()
					GetFocusNavigationStore(false).unfocusChatInputBar()
				end, "chat")
			end
		end
	end
end

function AppLayout:syncChatWindowVisibilityForStatusTracking()
	if not FFlagExpChatWindowStatusEventFixes then
		return
	end

	local lastTrackedChatVisible = self:isChatSurfaceVisibleForStatusTracking()
	if self.lastTrackedChatVisible == lastTrackedChatVisible then
		return
	end

	self.lastTrackedChatVisible = lastTrackedChatVisible
	if lastTrackedChatVisible then
		self.ChatWindowStatusStore.setOpenTimerStarted(os.clock())
	else
		self.ChatWindowStatusStore.setClosedTimerStarted(os.clock())
		self.props.timer:stop()
		self.props.textTimer:stop()
	end
end

function AppLayout:didMount()
	if FFlagExpChatWindowStatusEventFixes then
		self:syncChatWindowVisibilityForStatusTracking()

		if self:isChatSurfaceVisibleForStatusTracking() then
			self.props.timer:start():andThen(function()
				if self:isChatSurfaceVisibleForStatusTracking() then
					self.ChatWindowStatusStore.setBackgroundTimerStarted(os.clock())
				end
				self.backgroundTransparencyMotor:setGoal(Otter.spring(1, options))
			end)

			self.props.textTimer:start():andThen(function()
				if self:isChatSurfaceVisibleForStatusTracking() then
					self.ChatWindowStatusStore.setTextTimerStarted(os.clock())
				end
				self.textTransparencyMotor:setGoal(Otter.spring(1, options))
			end)
		end
	else
		self.props.timer:start():andThen(function()
			if getFFlagExpChatTriggerWindowStatusEvent() then
				self.ChatWindowStatusStore.setBackgroundTimerStarted(os.clock())
			end
			self.backgroundTransparencyMotor:setGoal(Otter.spring(1, options))
		end)

		self.props.textTimer:start():andThen(function()
			if getFFlagExpChatTriggerWindowStatusEvent() then
				self.ChatWindowStatusStore.setTextTimerStarted(os.clock())
			end
			self.textTransparencyMotor:setGoal(Otter.spring(1, options))
		end)
	end

	if FFlagExpChatWindowLayoutRules then
		local displayStore = Display.GetDisplayStore(false)
		self.disposeChatWindowLayoutEffect = createEffect(function(p)
			local _viewportSize = displayStore.getViewportSize(p)
			local _displaySize = displayStore.getDisplaySize(p)
			if FFlagExpChatUseChatConfigStore and self.ChatConfigurationStore then
				local _chatWindowSettings = self.ChatConfigurationStore.getChatWindowSettings(p)
			end
			self:updateChatWindowLayout()
		end)
	end
end

function AppLayout:getChatWindowLayoutContext()
	local chatWindowSettings
	if FFlagExpChatUseChatConfigStore and self.ChatConfigurationStore then
		chatWindowSettings = self.ChatConfigurationStore.getChatWindowSettings(false)
	else
		chatWindowSettings = self.props.chatWindowSettings
	end
	local displayStore = Display.GetDisplayStore(false)
	local viewportSize = displayStore.getViewportSize(false)

	if viewportSize.X <= 1 or viewportSize.Y <= 1 then
		return nil
	end

	local success, platform = pcall(UserInputService.GetPlatform, UserInputService)

	return {
		orientation = viewportSize.X < viewportSize.Y and "Portrait" or "Landscape",
		displaySize = displayStore.getDisplaySize(false),
		viewingDistance = isTenFootInterface() and "Far" or "Near",
		platform = if success then platform else nil,
		viewportSizeInPoints = viewportSize,
		developer = table.freeze({
			WidthScale = chatWindowSettings.WidthScale or 1,
			HeightScale = chatWindowSettings.HeightScale or 1,
			HorizontalAlignment = self.props.chatLayoutAlignment.HorizontalAlignment,
			VerticalAlignment = self.props.chatLayoutAlignment.VerticalAlignment,
		}),
	}
end

function AppLayout:updateChatWindowLayout()
	local chatWindowLayoutContext = self:getChatWindowLayoutContext()

	if chatWindowLayoutContext == nil or tutils.deepEqual(chatWindowLayoutContext, self.chatWindowLayoutContext) then
		return
	end
	self.chatWindowLayoutContext = chatWindowLayoutContext

	local chatWindowLayout = resolveChatWindowLayout(
		chatWindowLayoutContext,
		ChatWindowLayoutRules,
		self.state.chatWindowLayoutRule
	)
	local name = if chatWindowLayout then chatWindowLayout.name else nil
	local reportedChatWindowLayout = name or "none"
	if reportedChatWindowLayout ~= self.reportedChatWindowLayout then
		self.reportedChatWindowLayout = reportedChatWindowLayout
		ChatWindowLayoutCounters.reportApplied(reportedChatWindowLayout)
	end

	if chatWindowLayout ~= self.state.chatWindowLayoutRule then
		self:setState({ chatWindowLayoutRule = if chatWindowLayout == nil then Roact.None else chatWindowLayout })
	end
end

function AppLayout:didUpdate(data, p)
	if
		FFlagExpChatClearStaleSelectionOnClose
		and (
			data.isChatWindowVisible and not self.props.isChatWindowVisible
			or data.renderingFriends and not self.props.renderingFriends
		)
	then
		local selectedCoreObject = GuiService.SelectedCoreObject
		if selectedCoreObject == nil or not selectedCoreObject:IsDescendantOf(game) then
			if selectedCoreObject ~= nil then
				GuiService.SelectedCoreObject = nil
			end
			GetTransparencyStore(false).clearWindowFocusInput()
		end
	end

	if FFlagExpChatWindowLayoutRules then
		self:updateChatWindowLayout()

		local chatWindowLayoutRule = self.state.chatWindowLayoutRule
		local isChatWindowVisible = not data.isChatWindowVisible and self.props.isChatWindowVisible
		local v = self.props.isChatWindowVisible and chatWindowLayoutRule ~= p.chatWindowLayoutRule
		if (isChatWindowVisible or v) and chatWindowLayoutRule and chatWindowLayoutRule.logExposure then
			chatWindowLayoutRule.logExposure()
		end
	end

	if not FFlagExpChatWindowStatusEventFixes then
		return
	end

	local isChatWindowVisible = data.isChatWindowVisible or data.isChatInputBarVisible
	local chatSurfaceVisibleForStatusTracking = self:isChatSurfaceVisibleForStatusTracking()
	if isChatWindowVisible == chatSurfaceVisibleForStatusTracking then
		return
	end

	self:syncChatWindowVisibilityForStatusTracking()

	if chatSurfaceVisibleForStatusTracking then
		self.resetBackgroundTransparency()
		self.resetTextTransparency()
	end
end

function AppLayout:render()
	if FocusNavigationExperiment.isBackupExposureLoggingEnabled and self.isChatSurfaceVisibleForStatusTracking() then
		FocusNavigationExperiment.logExposure()
	end

	if getFFlagExpChatTriggerWindowStatusEvent() and not FFlagExpChatWindowStatusEventFixes then
		if self.props.isChatWindowVisible or self.props.isChatInputBarVisible then
			self.ChatWindowStatusStore.setOpenTimerStarted(os.clock())
		else
			self.ChatWindowStatusStore.setClosedTimerStarted(os.clock())
		end
	end
	local chatWindowSettings = if FFlagExpChatUseChatConfigStore and self.ChatConfigurationStore
		then self.ChatConfigurationStore.getChatWindowSettings(false)
		else self.props.chatWindowSettings

	local backgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(
		chatWindowSettings,
		self.props.clientSettings
	)
	local backgroundColor = ClientSettingsUtility.getBackgroundColor(chatWindowSettings, self.props.clientSettings)
	local v2

	local renderingFriends = self.props.renderingFriends
	local isExperienceChatRendered = self.props.isExperienceChatRendered

	local isChatInputBarVisible = self.props.isChatInputBarVisible
	local chatStatus = self.state.chatStatus
	local v3 = isChatInputBarVisible and showChatEnabledUI(chatStatus)

	if isInExperienceUIVREnabled then
		if self.props.isSpatialUIEnabled then
			local isChannelBarVisible = getFFlagExpChatConditionallyMountAppLayout() and self.props.isChannelBarVisible
			if isChannelBarVisible and v3 then
				v2 = v.WITH_CHANNEL_CHATINPUT_BAR
			elseif isChannelBarVisible and not v3 then
				v2 = v.WITH_CHANNEL_BAR
			elseif not isChannelBarVisible and v3 then
				v2 = v.WITH_CHATINPUT_BAR
			else
				v2 = v.DEFAULT
			end
		else
			v2 = UDim2.fromScale(
				Config.ChatWindowSize.X.Scale * chatWindowSettings.WidthScale,
				Config.ChatWindowSize.Y.Scale * chatWindowSettings.HeightScale
			)
		end
	end

	local showEnableChatButton = FFlagDebugForceEnableChatButtonOn
		or not isChatRegionLocked() and self.props.canPlatformEnableChat() and chatStatus == "AgeVerificationRequired"

	local available = defineFastFlag and FFlagExpChatPresetChatEnabled and self.state.isPresetFlyOutAvailable

	local fullWidthButton = FFlagExpChatPresetChatEnabled
		and self.state.isPresetFlyOutAvailable
		and not showEnableChatButton
		and not v3

	local hasTargetTextChannel = if FFlagExpChatPresetButtonGlobalTabFix
		then self.state.isPresetChatAvailable == true and (self.props.targetTextChannel ~= nil or FFlagExpChatUniverseChatPresetEnabled)
		else nil

	if FFlagExpChatPresetButtonGlobalTabFix then
		available = defineFastFlag and FFlagExpChatPresetChatEnabled and self.state.isPresetChatAvailable == true

		fullWidthButton = FFlagExpChatPresetChatEnabled and hasTargetTextChannel and not showEnableChatButton and not v3
	end

	local function fn(selectionImageObject)
		local createElement = Roact.createElement
		local props = {
			AnchorPoint = self.props.chatLayoutAlignment.AnchorPoint,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			Position = self.props.chatLayoutAlignment.Position,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionGroup = true,
			Size = if isInExperienceUIVREnabled then v2
				elseif self.props.isSpatialUIEnabled
				then UDim2.fromScale(0.95, 0.68)
				else UDim2.fromScale(
					Config.ChatWindowSize.X.Scale * chatWindowSettings.WidthScale,
					Config.ChatWindowSize.Y.Scale * chatWindowSettings.HeightScale
				),

			[Roact.Change.AbsoluteSize] = self.onChatFrameLayoutChanged,
			[Roact.Change.AbsolutePosition] =
				if FFlagExpChatPresetChatEnabled then self.onChatFrameLayoutChanged else nil,

			[Roact.Event.SelectionChanged] = self.onContainerSelectionChanged,
			[Roact.Ref] = if FFlagDebugFriendsChat or FFlagExpChatTabShortcutNav or FFlagExpChatGenericChatFocus
				then self.setChatContainerRef
				else nil,
		}

		local uiSizeConstraint = Roact.createElement("UISizeConstraint", {
			MaxSize = if self.props.isSpatialUIEnabled
				then Vector2.new(math.huge, math.huge)
				else Vector2.new(Config.ChatWindowMaxWidth, math.huge),
		})
		local layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = self.props.chatLayoutAlignment.UIListLayoutVerticalAlignment,
		})

		local topBorder = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/TopRoundedRect8px.png",
			ImageColor3 = backgroundColor,
			ImageTransparency = self.transparencyValue:map(function(value: number)
				return backgroundTransparency + value * (1 - backgroundTransparency)
			end),
			LayoutOrder = 1,
			SelectionImageObject = selectionImageObject,
			Selectable = true,
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 0, 0, 8),
			SliceCenter = Rect.new(8, 8, 24, 32),
			Visible = (self.props.isChatWindowVisible or self.props.isChatInputBarVisible)
				and not self.props.isChannelBarVisible,
			[Roact.Event.MouseEnter] = self.props.onHovered,
			[Roact.Event.MouseLeave] = self.props.onUnhovered,
			[Roact.Ref] = self.topBorderRef,
		}, {
			uiSizeConstraint = Roact.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(Config.ChatWindowMaxWidth, math.huge),
			}),
		})
		local topPadding = Roact.createElement("Frame", {
			LayoutOrder = 1,

			Size = if renderingFriends then UDim2.fromScale(1, 0) else UDim2.new(1, 0, 0, 8),
			Visible = self.props.isChannelBarVisible,
			BackgroundTransparency = self.transparencyValue:map(function(value: number)
				return backgroundTransparency + value * (1 - backgroundTransparency)
			end),
			BackgroundColor3 = if defineFastFlag3 then backgroundColor else chatWindowSettings.BackgroundColor3,
			BorderSizePixel = 0,
			[Roact.Event.MouseEnter] = self.props.onHovered,
			[Roact.Event.MouseLeave] = self.props.onUnhovered,
			ZIndex = 0,
		})

		local chatWindow
		if isExperienceChatRendered then
			chatWindow = (
				not (
					getFFlagExpChatConditionallyMountAppLayout()
					and (not FFlagExpChatEnableV2ChatWindow or not FFlagExpChatKeepV2PoolMounted)
				)
				or self.props.isChatWindowVisible
			)
				and Roact.createElement(ChatWindow, {
					LayoutOrder = 2,
					size = UDim2.fromScale(1, 1),
					transparencyValue = self.transparencyValue,
					textTransparency = self.textTransparencyValue,
					onHovered = self.props.onHovered,
					onUnhovered = self.props.onUnhovered,
					mutedUserIds = self.props.mutedUserIds,
					activateWhisperMode = self.props.activateWhisperMode,
					resetTargetChannel = self.props.resetTargetChannel,
					visible = self.props.isChatWindowVisible,
					onAbsoluteSizeChanged = self.onAbsoluteSizeChanged,
					onAbsolutePositionChanged = self.onAbsolutePositionChanged,
					chatWindowSettings = chatWindowSettings,
					showTranslationButton = self.props.showTranslationButton,
					isChannelBarVisible = self.props.isChannelBarVisible,
					isSpatialUIEnabled = self.props.isSpatialUIEnabled,
				})
		end

		local presetChatTray
		if
			not isExperienceChatRendered
			or not FFlagExpChatPresetChatEnabled
			or not FFlagExpChatPresetChatSendEnabled
		then
			presetChatTray = nil
		else
			presetChatTray = Roact.createElement(PresetChatGate, {
				layoutMode = Constants.LayoutMode.Tray,
				targetTextChannel = self.props.targetTextChannel,
			}, {
				Tray = Roact.createElement(PresetChatTray, {
					textChannel = self.props.targetTextChannel,
					onSendChat = self.props.onSendChat,
					onSendGlobalChat = self.props.onSendGlobalChat,
				}),
			})
		end

		local chatInputBar = if not isExperienceChatRendered or FFlagExpChatNewInputBar then nil
			elseif available then Roact.createElement(PresetChatInputRow, {
				transparencyValue = self.transparencyValue,
				backgroundColor3 = backgroundColor,
				backgroundTransparency = backgroundTransparency,
				isChatWindowVisible = self.props.isChatWindowVisible,
				isChatInputBarVisible = v3,
				targetTextChannel = self.props.targetTextChannel,
				onSendChat = self.props.onSendChat,
				onSendGlobalChat = self.props.onSendGlobalChat,
				resetTargetChannel = self.props.resetTargetChannel,
				onAbsoluteSizeChanged = self.onAbsoluteSizeChanged,
				onAbsolutePositionChanged = self.onAbsolutePositionChanged,
				chatWindowSettings = chatWindowSettings,
				isChannelBarVisible = self.props.isChannelBarVisible,
				isSpatialUIEnabled = self.props.isSpatialUIEnabled,
				showEnableChatButton = showEnableChatButton,
				onHovered = self.props.onHovered,
				onUnhovered = self.props.onUnhovered,
				onEnableChatActivated = function()
					manuallyInvokeAmpUpsell("InExperienceTextChatUpsell")
				end,
				presetLayoutMode = self.state.presetLayoutMode,
				isPresetButtonHidden = if FFlagExpChatPresetButtonGlobalTabFix then not hasTargetTextChannel else nil,
			})
			else Roact.createElement(ChatInput, {
				LayoutOrder = 3,
				addTopPadding = self.props.isChatWindowVisible,
				onSendChat = self.props.onSendChat,
				onSendGlobalChat = self.props.onSendGlobalChat,
				transparencyValue = self.transparencyValue,
				resetTargetChannel = self.props.resetTargetChannel,
				visible = v3,
				onAbsoluteSizeChanged = self.onAbsoluteSizeChanged,
				onAbsolutePositionChanged = self.onAbsolutePositionChanged,
				chatWindowSettings = chatWindowSettings,
				isChannelBarVisible = self.props.isChannelBarVisible,
				isSpatialUIEnabled = self.props.isSpatialUIEnabled,
			})

		local friendsChat
		if renderingFriends and self.props.isChatWindowVisible then
			friendsChat = Roact.createElement(FriendsChatDependencyBridge, {}, {
				friendsChatMain = Roact.createElement(FriendsChatMain, {
					parentLayoutOrder = 2,

					chatWindowSettings = chatWindowSettings,
					transparencyValue = self.transparencyValue,
					textTransparency = self.textTransparencyValue,
					isSpatialUIEnabled = self.props.isSpatialUIEnabled,

					isChannelBarVisible = self.props.isChannelBarVisible,
					onHovered = self.props.onHovered,
					onUnhovered = self.props.onUnhovered,
					onAbsoluteSizeChanged = self.onAbsoluteSizeChanged,
					onAbsolutePositionChanged = self.onAbsolutePositionChanged,
				}),
			})
		end

		local enableChatButton = if not isExperienceChatRendered or FFlagExpChatNewInputBar or available or not showEnableChatButton
			then nil
			else Roact.createElement(EnableChatButton, {
				chatWindowSettings = chatWindowSettings,
				transparencyValue = self.transparencyValue,
				addTopPadding = self.props.isChatWindowVisible,
				onHovered = self.props.onHovered,
				onUnhovered = self.props.onUnhovered,
				isSpatialUIEnabled = self.props.isSpatialUIEnabled,
				LayoutOrder = 3,
				visible = self.props.isChatWindowVisible or self.props.isChatInputBarVisible,
				onActivated = function()
					manuallyInvokeAmpUpsell("InExperienceTextChatUpsell")
				end,
			})
		local chatInputRow

		if not isExperienceChatRendered or not FFlagExpChatNewInputBar then
			chatInputRow = nil
		else
			local roactCreateElement = Roact.createElement
			local flag = false

			local props2 = {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = self.transparencyValue:map(function(value: number)
					return backgroundTransparency + value * (1 - backgroundTransparency)
				end),
				BorderSizePixel = 0,
				LayoutOrder = 3,
				Size = UDim2.fromScale(1, 0),
				Visible = not FFlagExpChatPresetChatEnabled
					or self.props.isChatWindowVisible
					or self.props.isChatInputBarVisible,

				ZIndex = 2,
				[Roact.Event.MouseEnter] = self.props.onHovered,
				[Roact.Event.MouseLeave] = self.props.onUnhovered,
			}
			local uiListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			})
			local uiPadding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
			})
			local presetFlyOutWrapper

			if
				FFlagExpChatPresetChatEnabled
				and (if FFlagExpChatPresetButtonGlobalTabFix then hasTargetTextChannel else self.state.isPresetFlyOutAvailable)
			then
				presetFlyOutWrapper = Roact.createElement(
					"CanvasGroup",
					{
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						GroupTransparency = self.transparencyValue,
						LayoutOrder = 1,
						Size = if fullWidthButton
							then UDim2.fromScale(1, 0)
							else UDim2.fromOffset(Config.PresetChat.ButtonWidth, 0),
						Visible = if defineFastFlag4
							then self.props.isChatWindowVisible or self.props.isChatInputBarVisible
							else nil,
					},
					{
						PresetEntry = if self.state.presetLayoutMode == Constants.LayoutMode.Tray
							then Roact.createElement(PresetChatButton, {
								baseTransparency = 0,
								targetTextChannel = self.props.targetTextChannel,
								addTopPadding =
									if FFlagExpChatCenterMobilePresetButton then self.props.isChatWindowVisible else nil,

								fullWidth = if FFlagExpChatPresetFullWidthButtonFixes then fullWidthButton else nil,
							})
							else Roact.createElement(PresetChatFlyOut, {
								addTopPadding = self.props.isChatWindowVisible,
								fullWidthButton = fullWidthButton,
								textChannel = self.props.targetTextChannel,
								onSendChat = self.props.onSendChat,
								onSendGlobalChat = self.props.onSendGlobalChat,
							}),
					}
				)

				flag = true
			end

			if not flag then
				presetFlyOutWrapper = nil
			end

			local children = {
				UIListLayout = uiListLayout,
				UIPadding = uiPadding,
				presetFlyOutWrapper = presetFlyOutWrapper,
				fillArea = if defineFastFlag2 or not fullWidthButton
					then Roact.createElement("Frame", {
						AutomaticSize = if defineFastFlag2 and fullWidthButton
							then Enum.AutomaticSize.None
							else Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Size = if defineFastFlag2 and fullWidthButton
							then UDim2.new(0, 0, 0, 0)
							else UDim2.new(
								1,
								if (if FFlagExpChatPresetButtonGlobalTabFix then hasTargetTextChannel else self.state.isPresetFlyOutAvailable) then -(Config.PresetChat.ButtonWidth + 8) else 0,
								0,
								0
							),
						Visible = if defineFastFlag2 then not fullWidthButton else nil,
					}, {
						enableChatButton = if showEnableChatButton
							then Roact.createElement(EnableChatButton, {
								chatWindowSettings = chatWindowSettings,
								transparencyValue = self.transparencyValue,
								addTopPadding = self.props.isChatWindowVisible,
								onHovered = self.props.onHovered,
								onUnhovered = self.props.onUnhovered,
								isSpatialUIEnabled = self.props.isSpatialUIEnabled,
								visible = self.props.isChatWindowVisible or self.props.isChatInputBarVisible,
								onActivated = function()
									manuallyInvokeAmpUpsell("InExperienceTextChatUpsell")
								end,
							})
							else nil,

						chatInputBar = if defineFastFlag2 or v3
							then Roact.createElement(ChatInput, {
								addTopPadding = self.props.isChatWindowVisible,
								onSendChat = self.props.onSendChat,
								onSendGlobalChat = self.props.onSendGlobalChat,
								transparencyValue = self.transparencyValue,
								resetTargetChannel = self.props.resetTargetChannel,
								visible = if defineFastFlag2 then v3 else nil,
								onAbsoluteSizeChanged = self.onAbsoluteSizeChanged,
								onAbsolutePositionChanged = self.onAbsolutePositionChanged,
								chatWindowSettings = chatWindowSettings,
								isChannelBarVisible = self.props.isChannelBarVisible,
								isSpatialUIEnabled = self.props.isSpatialUIEnabled,
								onHovered = self.props.onHovered,
								onUnhovered = self.props.onUnhovered,
								suppressOuterBackground = true,
							})
							else nil,
					})
					else nil,
			}
			chatInputRow = roactCreateElement("Frame", props2, children)
		end

		local children = {
			uiSizeConstraint = uiSizeConstraint,
			layout = layout,
			topBorder = topBorder,
			topPadding = topPadding,
			chatWindow = chatWindow,
			presetChatTray = presetChatTray,
			chatInputBar = chatInputBar,
			friendsChat = friendsChat,
			enableChatButton = enableChatButton,
			chatInputRow = chatInputRow,
			channelBar = (not getFFlagExpChatConditionallyMountAppLayout() or self.props.isChannelBarVisible)
				and Roact.createElement(ChannelBar, {
					LayoutOrder = if renderingFriends then 100 else 4,
					size = UDim2.fromScale(1, 1),
					transparencyValue = self.transparencyValue,
					onHovered = self.props.onHovered,
					onUnhovered = self.props.onUnhovered,
					chatWindowSettings = chatWindowSettings,
					visible = self.props.isChannelBarVisible,
					topBorderRef = self.topBorderRef,
				}),
			bottomBorder = if renderingFriends
				then nil
				else Roact.createElement("ImageLabel", {
					Name = "bottomBorder",
					BackgroundTransparency = 1,
					Image = "rbxasset://textures/ui/BottomRoundedRect8px.png",
					ImageColor3 = backgroundColor,
					ImageTransparency = self.transparencyValue:map(function(value: number)
						return backgroundTransparency + value * (1 - backgroundTransparency)
					end),
					LayoutOrder = 5,
					ScaleType = Enum.ScaleType.Slice,
					Size = UDim2.new(1, 0, 0, 8),
					SliceCenter = Rect.new(8, 0, 24, 16),
					Visible = self.props.isChatWindowVisible or self.props.isChatInputBarVisible,
					[Roact.Event.MouseEnter] = self.props.onHovered,
					[Roact.Event.MouseLeave] = self.props.onUnhovered,
				}, {
					uiSizeConstraint = Roact.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(Config.ChatWindowMaxWidth, math.huge),
					}),
				}),
		}

		local appLayout = createElement("Frame", props, children)

		return Roact.createElement(SpatialUI.Provider, {
			value = { isSpatialUIEnabled = self.props.isSpatialUIEnabled },
		}, {
			appLayout = Roact.createElement(ChatPlatformProvider, {}, { appLayout = appLayout }),
		})
	end
	return Roact.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = self.focusNavigationService },
		{
			CursorProvider = Roact.createElement(SelectionCursorProvider, {}, {
				NewCursorProvider = Roact.createElement(CursorProvider, {}, {
					withSelectionCursorProvider(function(callback)
						return fn(callback(CursorKind.Invisible))
					end),
				}),
			}),
		}
	)
end

function AppLayout:debugInjectFakeMessages()
	if self.debugInjectionThread ~= nil then
		task.cancel(self.debugInjectionThread)
		self.debugInjectionThread = nil
	end

	local renderingFriends = self.props.renderingFriends
	local activeConversationId = GetFriendsChatRealtimeStore(false).getActiveConversationId(false)
		or FStringDebugFriendsChatConversationId

	if renderingFriends and (activeConversationId == nil or activeConversationId == "") then
		return
	end

	self.debugInjectionThread = task.spawn(function()
		local conversationMessageStore = if renderingFriends then GetConversationMessageStore(false) else nil
		local conversationMessageListStore = if renderingFriends then GetConversationMessageListStore(false) else nil
		local messagesStore = if not renderingFriends then GetMessagesStore(false) else nil

		for i = 1, 50 do
			if renderingFriends then
				local id = `debug-fake-{tostring(os.clock())}-{i}`
				conversationMessageStore.upsertMessages({
					[id] = {
						id = id,
						type = "user",
						content = `Fake friends-chat debug message #{i}`,
						created_at = DateTime.now():ToIsoDate(),

						sender_user_id = (i - 1) % 5 + 1,
					},
				})
				conversationMessageListStore.prependMessages(activeConversationId, { id })
			elseif messagesStore ~= nil then
				messagesStore.addSystemMessage(`Fake exp-chat debug message #{i}`, "RBXGeneral", nil, nil, false)
			end
			if i < 50 then
				task.wait(0.1)
			end
		end

		self.debugInjectionThread = nil
	end)
end

local function isVisibleWithin(guiObject, current): boolean
	local guiObject2 = guiObject
	while guiObject2 ~= nil do
		if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
			return false
		end
		if guiObject2 == current then
			break
		end
		guiObject2 = guiObject2.Parent
	end
	return true
end

function AppLayout:debugSeedFocusNavigation()
	local current = if self.debugContainerRef then self.debugContainerRef.current else nil
	if current == nil then
		return
	end
	local current2 = if self.topBorderRef then self.topBorderRef.current else nil
	for _, guiObject in current:GetDescendants() do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Selectable
			and guiObject ~= current2
			and isVisibleWithin(guiObject, current)
		then
			GuiService.SelectedCoreObject = guiObject
			return
		end
	end
end

function AppLayout:willUnmount()
	if FFlagExpChatWindowStatusEventFixes then
		self.props.timer:stop()
		self.props.textTimer:stop()
		if self.ChatWindowStatusStore.getCurrentChatWindowState(false) ~= "closed" then
			self.ChatWindowStatusStore.setClosedTimerStarted(os.clock())
		end
	end

	if self.debugKeybindConnection then
		self.debugKeybindConnection:Disconnect()
		self.debugKeybindConnection = nil
	end
	if self.debugInjectionThread ~= nil then
		task.cancel(self.debugInjectionThread)
		self.debugInjectionThread = nil
	end

	self.disposeBackgroundEffect()
	self.disposeTextEffect()

	self.textTransparencyMotor:destroy()
	self.backgroundTransparencyMotor:destroy()

	if getFFlagExpChatTriggerWindowStatusEvent() and self.localPlayerLeavingConnection then
		self.localPlayerLeavingConnection:Disconnect()
	end

	if FFlagExpChatUseChatConfigStore and self.disposeChatWindowSettingsEffect then
		self.disposeChatWindowSettingsEffect()
	end

	if FFlagExpChatUseChatConfigStore and self.disposeChatInputBarSettingsEffect then
		self.disposeChatInputBarSettingsEffect()
	end

	if self.disposeChatStatusEffect then
		self.disposeChatStatusEffect()
	end

	if FFlagExpChatPresetChatEnabled and self.disposePresetFlyOutAvailableEffect then
		self.disposePresetFlyOutAvailableEffect()
	end

	if FFlagExpChatWindowLayoutRules and self.disposeChatWindowLayoutEffect then
		self.disposeChatWindowLayoutEffect()
	end
end

return AppLayout