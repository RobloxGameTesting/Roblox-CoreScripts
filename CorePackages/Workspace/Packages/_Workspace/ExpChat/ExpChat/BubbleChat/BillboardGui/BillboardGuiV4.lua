local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)
local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local List = require(parent.llama).List
local Otter = require(parent.Otter)
local tutils = require(parent.tutils)
local SharedFlags = require(parent.SharedFlags)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local Signals = require(parent.Signals)
local createEffect = Signals.createEffect
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local BubbleChat = script:FindFirstAncestor("BubbleChat")
local VoiceIndicator = require(BubbleChat.VoiceIndicator)
local BlankBubble = require(BubbleChat.BlankBubble)
local BubbleChatList = require(BubbleChat.BubbleChatList)
local ChatBubbleDistant = require(BubbleChat.ChatBubbleDistant)
local GlobalFlags = require(ExpChat.GlobalFlags)
local Helpers = BubbleChat.Helpers

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local getSettingsForMessage = require(Helpers.getSettingsForMessage)
local getDisplayedBubbleMessages = require(Helpers.getDisplayedBubbleMessages)
local getBubbleChatStartTimeMillis = require(Helpers.getBubbleChatStartTimeMillis)
local getServerTimeNowMillis = require(Helpers.getServerTimeNowMillis)
local getBubbleDurationInMillis = require(Helpers.getBubbleDurationInMillis)
local getBorderlessBubbleChatRenderDistance = require(Helpers.getBorderlessBubbleChatRenderDistance)
local isBorderlessBubbleChatMessage = require(Helpers.isBorderlessBubbleChatMessage)

local defineFastFlag = game:DefineFastFlag("SelfViewNoApi", false)

local PlayerButtons = require(BubbleChat.PlayerButtons)

local FFlagEasierUnmuting = require(ExpChat.Flags.FFlagEasierUnmuting)
local defineFastFlag2 = game:DefineFastFlag("ExpChatMemoBillboardGui", false)
local defineFastFlag3 = game:DefineFastFlag("StopBubbleChatReactWarning", false)

local defineFastInt = game:DefineFastInt("ExperienceChatHeartbeatIncrement", 5)
local FFlagExpChatUseAdorneeStore = SharedFlags.FFlagExpChatUseAdorneeStore

local FFlagExpChatUseProximityStore = SharedFlags.FFlagExpChatUseProximityStore

local defineFastInt2 = game:DefineFastInt("ExpChatProximityStoreExtraRendersBeforeUnmount", 10)
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local isBorderlessBubbleChatEnabled = require(ExpChat.isBorderlessBubbleChatEnabled)

local vector2 = Vector2.new(28, 28)

local function getRecentMessages(options, p, maxBubbles)
	local v = workspace:GetServerTimeNow() * 1000
	local options2 = options or {}

	return List.filter(options2, function(option, p2): boolean
		if option.isVisibleInBubbleChat then
			return p2 > #options - maxBubbles and v - option.timestamp.UnixTimestampMillis < p
		end
		return false
	end)
end

local BubbleChatBillboard = (if defineFastFlag3 then Roact.Component else Roact.PureComponent):extend(
	"BubbleChatBillboard"
)

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local currentCamera = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	currentCamera = workspace.CurrentCamera
end)

function BubbleChatBillboard:init()
	local selfViewVisibility
	local selfViewEnabled
	if GlobalFlags.AvatarChatEnabled then
		local getSelfViewVisibility = self.props.selfViewListenerChanged.getSelfViewVisibility
		selfViewVisibility = getSelfViewVisibility()

		selfViewEnabled = defineFastFlag
			or StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.All)
			or StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.SelfView)
	end

	if FFlagExpChatUseProximityStore then
		local context = ExpChatShared.context
		self.ProximityStore = context and context.proximityStore
		self.invisibleCount, self.setInvisibleCount = Roact.createBinding(100)

		self.renderDistanceBinding, self.updateRenderDistanceBinding = Roact.createBinding(false)
		self.maximizeDistanceBinding, self.updateMaximizeDistanceBinding = Roact.createBinding(false)
	end

	self:setState({
		isInsideRenderDistance = false,
		isInsideMaximizeDistance = false,
		savedChatSettings = self.props.chatSettings,
		selfViewOpen = selfViewVisibility,
		selfViewEnabled = selfViewEnabled,
		voiceTimedOut = false,
		voiceStateCounter = 0,
		lastVoiceState = nil,
		filteredMessages = {},
	})

	self.isMounted = false
	self.offset, self.updateOffset = Roact.createBinding(Vector3.new())
	self.offsetMotor = Otter.createSingleMotor(0)
	self.offsetMotor:onStep(function(y)
		self.updateOffset(Vector3.new(0, y, 0))
	end)
	self.offsetGoal = 0

	if isBorderlessBubbleChatEnabled() then
		self.borderlessDistanceTransparency, self.updateBorderlessDistanceTransparency = Roact.createBinding(0)

		self.borderlessBillboardMaxDistance, self.updateBorderlessBillboardMaxDistance = Roact.createBinding(getBorderlessBubbleChatRenderDistance(self.props.chatSettings))
		self.isInsideBorderlessRenderDistance = nil
		self.borderlessDistanceFadeConnection = nil
	end

	self.adorneeBinding, self.updateAdorneeBinding = Roact.createBinding(nil)
	self.localAdorneeBinding, self.updateLocalAdorneeBinding = Roact.createBinding(nil)

	if FFlagExpChatUseProximityStore then
		self.voiceTimedOutBinding, self.setVoiceTimedOutBinding = Roact.createBinding(false)
	end

	self.heartbeatCount = 0

	self.lastDistanceUpdate = 0

	function self.onLastBubbleFadeOut()
		if isBorderlessBubbleChatEnabled() and self.isMounted and self.state.isShowingBorderlessBubbleChat then
			self:setState({ isShowingBorderlessBubbleChat = false })
		end

		if self.props.onFadeOut and not self.isFadingOut then
			self.isFadingOut = true
			self.props.onFadeOut(self.props.userId)
		end
	end

	function self.wrappedOnClickVoiceIndicator(a, b)
		return self.props.onClickedVoiceIndicator(a, b, "bubblechat")
	end

	local localPlayer = Players.LocalPlayer

	local iconStyle = if localPlayer
		then self.props.userId ~= tostring(localPlayer.UserId) and "SpeakerDark" or "MicDark"
		else "SpeakerDark"

	function self.renderInsert()
		return Roact.createElement(VoiceIndicator, {
			userId = self.props.userId,
			getIcon = self.props.getIconVoiceIndicator,
			onClicked = self.wrappedOnClickVoiceIndicator,
			iconStyle = iconStyle,
		})
	end

	if GlobalFlags.AvatarChatEnabled then
		local selfViewVisibilityUpdatedSignal = self.props.selfViewListenerChanged.selfViewVisibilityUpdatedSignal
		local getSelfViewVisibility = self.props.selfViewListenerChanged.getSelfViewVisibility

		local function callback()
			self:setState({ selfViewOpen = getSelfViewVisibility() })
		end
		self.selfViewConnection = selfViewVisibilityUpdatedSignal:connect(callback)
	end

	self.MessagesStore = GetMessagesStore(false)

	if FFlagExpChatUseChatConfigStore then
		self.ChatConfigurationStore = GetChatConfigurationStore(false)
	end
end

function BubbleChatBillboard:checkCounterForTimeout(voiceStateCounter)
	if
		Players.LocalPlayer
		and self.props.userId ~= tostring(Players.LocalPlayer.UserId)
		and self.state.lastVoiceState ~= "Talking"
		and self.state.voiceStateCounter ~= voiceStateCounter
	then
		local stateVoiceStateCounter = self.state.voiceStateCounter
		delay(1, function()
			if self.state.voiceStateCounter == stateVoiceStateCounter and self.isMounted then
				if FFlagExpChatUseProximityStore then
					self.setVoiceTimedOutBinding(true)
				else
					self:setState({ voiceTimedOut = true })
				end
			end
		end)
	end
end

function BubbleChatBillboard:getVerticalOffset()
	local effectiveAdornee = self:getEffectiveAdornee(false)

	if effectiveAdornee and effectiveAdornee:IsA("Model") then
		local cframe, size = effectiveAdornee:GetBoundingBox()
		local adorneeInstance = getAdorneeInstance(effectiveAdornee, self.state.savedChatSettings.AdorneeName)
		if not adorneeInstance then
			return size.Y / 2
		elseif adorneeInstance:IsA("BasePart") then
			local localPoint = cframe:PointToObjectSpace(adorneeInstance.Position)
			return size.Y / 2 - localPoint.Y
		end
		return 0
	elseif effectiveAdornee and effectiveAdornee:IsA("BasePart") then
		return effectiveAdornee.Size.Y / 2
	end
	return 0
end

function getAdorneeInstance(instance, childName: string)
	if not instance then
		return nil
	elseif instance:IsA("Model") then
		local instance2 = instance:FindFirstChild(childName, true) or instance.PrimaryPart

		if not instance2 or instance2:IsA("BasePart") or instance2:IsA("Attachment") then
			return instance2
		end
	elseif instance:IsA("BasePart") or instance:IsA("Attachment") then
		return instance
	end

	return nil
end

function BubbleChatBillboard:getEffectiveAdornee(flag: boolean?)
	if not FFlagExpChatUseAdorneeStore then
		return self.props.adornee
	end

	local context = ExpChatShared.context
	local adorneeStore = context and context.adorneeStore
	if adorneeStore and self.props.userId then
		local adornee = adorneeStore.getAdornee(self.props.userId)
		if adornee then
			local result = adornee(flag or false)
			if result then
				return result
			end
		end
	end

	return self.props.partOrModel
end

function BubbleChatBillboard:shouldRenderCaret()
	local chatSettings
	if FFlagExpChatUseChatConfigStore then
		chatSettings = self.ChatConfigurationStore.getBubbleChatSettings(false)
	else
		chatSettings = self.state.savedChatSettings
	end

	return chatSettings.TailVisible and not self:shouldRenderPlayerButtons()
end

function BubbleChatBillboard:shouldRenderCaretNew(p)
	local savedChatSettings = self.state.savedChatSettings

	return savedChatSettings.TailVisible and not self:shouldRenderPlayerButtonsNew(p)
end

function BubbleChatBillboard:shouldRenderPlayerButtons()
	if not self.props.voiceEnabled or not self.props.isVoiceUIVisible then
		return false
	end

	local v
	if Players.LocalPlayer then
		v = self.props.userId == tostring(Players.LocalPlayer.UserId)
	else
		v = false
	end

	if FFlagExpChatUseProximityStore then
		if v and not self.props.testMode then
			if VRService.VREnabled or GlobalFlags.ChromeEnabled then
				return false
			end

			return not self.state.selfViewOpen
		end
	elseif v then
		if VRService.VREnabled or GlobalFlags.ChromeEnabled then
			return false
		end

		return not self.state.selfViewOpen
	end

	return self.props.voiceEnabled and not self.state.voiceTimedOut
end

function BubbleChatBillboard:shouldRenderPlayerButtonsNew(player)
	if not self.props.voiceEnabled or not self.props.isVoiceUIVisible then
		return false
	end

	local v
	if Players.LocalPlayer then
		v = self.props.userId == tostring(Players.LocalPlayer.UserId)
	else
		v = false
	end

	if v then
		if VRService.VREnabled or GlobalFlags.ChromeEnabled then
			return false
		end

		return not self.state.selfViewOpen
	end

	if player == nil then
		return self.props.voiceEnabled and not self.state.voiceTimedOut
	end
	return self.props.voiceEnabled and not player
end

local function messagesHaveChanged(filteredMessages, filteredMessages2): boolean
	local len = #filteredMessages
	local len2 = #filteredMessages2
	if len == 0 and len2 == 0 then
		return false
	end
	if len ~= len2 then
		return true
	end

	for k, filteredMessage in filteredMessages do
		if filteredMessage.messageId ~= filteredMessages2[k].messageId then
			return true
		elseif filteredMessage.text ~= filteredMessages2[k].text then
			return true
		end
	end
	return false
end

local v = { filteredMessages = true }
function BubbleChatBillboard:shouldComponentUpdate(p, p2): boolean
	if
		not FFlagExpChatUseProximityStore
		and self.state.isInsideRenderDistance ~= p2.isInsideRenderDistance
		and not p2.isInsideRenderDistance
	then
		return false
	end

	if messagesHaveChanged(self.state.filteredMessages, p2.filteredMessages) then
		return true
	end

	return not tutils.shallowEqual(p, self.props, v) or not tutils.shallowEqual(p2, self.state, v)
end

function BubbleChatBillboard:cancelBorderlessDistanceFade()
	if self.borderlessDistanceFadeConnection then
		self.borderlessDistanceFadeConnection:Disconnect()
		self.borderlessDistanceFadeConnection = nil
	end
end

function BubbleChatBillboard:setBorderlessDistanceVisible(isInsideBorderlessRenderDistance: boolean)
	if self.isInsideBorderlessRenderDistance == isInsideBorderlessRenderDistance then
		return
	end

	self.isInsideBorderlessRenderDistance = isInsideBorderlessRenderDistance
	self:cancelBorderlessDistanceFade()
	local v = if isInsideBorderlessRenderDistance then 0 else 1

	if self.borderlessBillboardMaxDistance:getValue() ~= math.huge then
		self.updateBorderlessDistanceTransparency(v)
		self.updateBorderlessBillboardMaxDistance(math.huge)
		return
	end

	local value = self.borderlessDistanceTransparency:getValue()
	if value == v then
		return
	end

	if not self.state.isShowingBorderlessBubbleChat or UserGameSettings.ReducedMotion then
		self.updateBorderlessDistanceTransparency(v)
		return
	end

	local elapsed = 0
	self.borderlessDistanceFadeConnection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local progress = math.min(elapsed / 0.25, 1)
		self.updateBorderlessDistanceTransparency(value + (v - value) * progress)
		if progress == 1 then
			self:cancelBorderlessDistanceFade()
		end
	end)
end

function BubbleChatBillboard:render()
	local chatSettings
	if FFlagExpChatUseChatConfigStore then
		chatSettings = self.ChatConfigurationStore.getBubbleChatSettings(false)
	else
		chatSettings = self.state.savedChatSettings
	end

	local instance
	if FFlagExpChatUseAdorneeStore then
		instance = self.adorneeBinding
	else
		instance = self.props.adornee or self.props.partOrModel
	end

	local adornee = if FFlagExpChatUseAdorneeStore
		then self.adorneeBinding:map(function(instance)
			return getAdorneeInstance(instance, self.state.savedChatSettings.AdorneeName)
		end)
		else getAdorneeInstance(instance, self.state.savedChatSettings.AdorneeName)

	local isLocalPlayer =
		if Players.LocalPlayer then self.props.userId == tostring(Players.LocalPlayer.UserId) else false

	if not FFlagExpChatUseAdorneeStore and not adornee then
		result:trace("No adornee for {}", self.state.shortId)
		return
	end

	local isShowingBorderlessBubbleChat = isBorderlessBubbleChatEnabled()
		and self.state.isShowingBorderlessBubbleChat == true

	local v = isShowingBorderlessBubbleChat and self.borderlessDistanceTransparency:getValue() < 1

	if FFlagExpChatUseProximityStore then
		if self.renderDistanceBinding:getValue() or self.props.testMode or v then
			self.setInvisibleCount(0)
		else
			if self.invisibleCount:getValue() > defineFastInt2 then
				return
			end

			self.setInvisibleCount(self.invisibleCount:getValue() + 1)
		end
	elseif not self.state.isInsideRenderDistance and not v then
		return
	end

	local mapped
	if FFlagExpChatUseProximityStore then
		mapped = Roact.joinBindings({
			renderDistance = self.renderDistanceBinding,
			maximizeDistance = self.maximizeDistanceBinding,
		}):map(function(value)
			return {
				isInsideMaximizeDistance = value.maximizeDistance,
				isDistant = not value.maximizeDistance,
			}
		end)
	end

	local children = {}

	local hasFilteredMessages = self.state.filteredMessages and #self.state.filteredMessages > 0

	local v2 = self.props.voiceEnabled and not self.state.voiceTimedOut

	if GlobalFlags.AvatarChatEnabled and isLocalPlayer then
		v2 = v2 and not self.state.selfViewOpen
	end

	if GlobalFlags.ChromeEnabled and isLocalPlayer then
		v2 = false
	end

	local v3 = v2 and not GlobalFlags.AvatarChatEnabled and not GlobalFlags.ChromeEnabled
	local renderInsert = if v2 then self.renderInsert else nil

	local mapped2
	if FFlagExpChatUseProximityStore then
		mapped2 = self.voiceTimedOutBinding:map(function(value)
			local v = self.props.voiceEnabled and not value
			if GlobalFlags.AvatarChatEnabled and isLocalPlayer then
				v = v and not self.state.selfViewOpen
			end
			if GlobalFlags.ChromeEnabled and isLocalPlayer then
				v = false
			end
			return v
		end)
	end

	local clientSettings = self.props.clientSettings

	if FFlagExpChatUseProximityStore then
		if self.props.testMode or GlobalFlags.AvatarChatEnabled or GlobalFlags.ChromeEnabled then
			local props = {
				Visible = if FFlagExpChatUseProximityStore and not self.props.testMode
					then self.voiceTimedOutBinding:map(function(value)
						return self:shouldRenderPlayerButtonsNew(value)
					end)
					else self:shouldRenderPlayerButtons(),
				chatSettings = self.props.chatSettings,
				isInsideMaximizeDistance = mapped:map(function(value)
					return value.isInsideMaximizeDistance
				end),
				LayoutOrder = 2,
				isLocalPlayer = isLocalPlayer,
				userId = self.props.userId,
				getIcon = self.props.getIconVoiceIndicator,
				hasCameraPermissions = self.props.hasCameraPermissions,
				hasMicPermissions = self.props.hasMicPermissions,
				onClickedVoiceIndicator = self.wrappedOnClickVoiceIndicator,
				onClickedCameraIndicator = self.props.onClickedCameraIndicator,
				voiceEnabled = self.props.voiceEnabled,
				displayCameraDeniedToast = self.props.displayCameraDeniedToast,
				isCamEnabledForUserAndPlace = self.props.isCamEnabledForUserAndPlace,
				setCameraPermissionStateFromControl = self.props.setCameraPermissionStateFromControl,
				getPermissions = self.props.getPermissions,
				isCameraOnlyUser = self.props.isCameraOnlyUser,
				isVoiceServiceInitialized = self.props.isVoiceServiceInitialized,
			}

			children.PlayerButtons = Roact.createElement(PlayerButtons, props)

			children.listLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				Padding = UDim.new(0, 8),
			})
			children.padding = Roact.createElement("UIPadding", { PaddingBottom = UDim.new(0, 8) })
		elseif v2 and hasFilteredMessages == false then
			children.VoiceBubble = Roact.createElement(BlankBubble, {
				chatSettings = chatSettings,
				userId = self.props.userId,
				renderInsert = renderInsert,
				insertSize = vector2,
				isDistant = not self.state.isInsideMaximizeDistance,
				clientSettings = clientSettings,
			})
		end
	elseif GlobalFlags.AvatarChatEnabled or GlobalFlags.ChromeEnabled then
		if self:shouldRenderPlayerButtons() then
			local props = {
				chatSettings = self.props.chatSettings,
				isInsideMaximizeDistance = self.state.isInsideMaximizeDistance,
				LayoutOrder = 2,
				isLocalPlayer = isLocalPlayer,
				userId = self.props.userId,
				getIcon = self.props.getIconVoiceIndicator,
				hasCameraPermissions = self.props.hasCameraPermissions,
				hasMicPermissions = self.props.hasMicPermissions,
				onClickedVoiceIndicator = self.wrappedOnClickVoiceIndicator,
				onClickedCameraIndicator = self.props.onClickedCameraIndicator,
				voiceEnabled = self.props.voiceEnabled,
				displayCameraDeniedToast = self.props.displayCameraDeniedToast,
				isCamEnabledForUserAndPlace = self.props.isCamEnabledForUserAndPlace,
				setCameraPermissionStateFromControl = self.props.setCameraPermissionStateFromControl,
				getPermissions = self.props.getPermissions,
				isCameraOnlyUser = self.props.isCameraOnlyUser,
				isVoiceServiceInitialized = self.props.isVoiceServiceInitialized,
			}

			children.PlayerButtons = Roact.createElement(PlayerButtons, props)

			children.listLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				Padding = UDim.new(0, 8),
			})
			children.padding = Roact.createElement("UIPadding", { PaddingBottom = UDim.new(0, 8) })
		end
	elseif v2 and hasFilteredMessages == false then
		children.VoiceBubble = Roact.createElement(BlankBubble, {
			chatSettings = chatSettings,
			userId = self.props.userId,
			renderInsert = renderInsert,
			insertSize = vector2,
			isDistant = not self.state.isInsideMaximizeDistance,
			clientSettings = clientSettings,
		})
	end

	if isShowingBorderlessBubbleChat then
		children.PlayerButtons = nil
	end

	local showCaret = self:shouldRenderCaret()

	if FFlagExpChatUseProximityStore then
		children.BubbleChatListContainer = Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = mapped:map(function(value)
				return value.isInsideMaximizeDistance or isShowingBorderlessBubbleChat
			end),
		}, {
			BubbleChatList = Roact.createElement(BubbleChatList, {
				userId = self.props.userId,
				isVisible = mapped:map(function(value)
					return value.isInsideMaximizeDistance or isShowingBorderlessBubbleChat
				end),
				onLastBubbleFadeOut = self.onLastBubbleFadeOut,
				chatSettings = chatSettings,
				renderFirstInsert = if v3 then renderInsert else nil,
				insertSize = vector2,
				messages = self.state.filteredMessages,
				clientSettings = clientSettings,
				isTextChatServiceOn = self.props.isTextChatServiceOn,
				showCaret = self.voiceTimedOutBinding:map(function(value)
					return self:shouldRenderCaretNew(value)
				end),
				isDistant = if isBorderlessBubbleChatEnabled()
					then mapped:map(function(value)
						return value.isDistant
					end)
					else nil,

				borderlessDistanceTransparency =
					if isBorderlessBubbleChatEnabled() then self.borderlessDistanceTransparency else nil,
			}),
		})

		if hasFilteredMessages and not isShowingBorderlessBubbleChat then
			children.DistantBubbleContainer = Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Visible = mapped:map(function(value)
					return not value.isInsideMaximizeDistance
				end),
			}, {
				DistantBubble = Roact.createElement(ChatBubbleDistant, {
					fadingOut = not self.state.filteredMessages or #self.state.filteredMessages == 0,
					onFadeOut = self.onLastBubbleFadeOut,
					chatSettings = chatSettings,
					renderInsert = if v3 then renderInsert else nil,
					insertSize = vector2,
					clientSettings = clientSettings,
					showCaret = self.voiceTimedOutBinding:map(function(value)
						return self:shouldRenderCaretNew(value)
					end),
				}),
			})
		end
	elseif self.state.isInsideMaximizeDistance or isShowingBorderlessBubbleChat then
		children.BubbleChatList = Roact.createElement(BubbleChatList, {
			userId = self.props.userId,
			isVisible = self.state.isInsideMaximizeDistance or isShowingBorderlessBubbleChat,
			onLastBubbleFadeOut = self.onLastBubbleFadeOut,
			chatSettings = chatSettings,
			renderFirstInsert = if v3 then renderInsert else nil,
			insertSize = vector2,
			messages = self.state.filteredMessages,
			clientSettings = clientSettings,
			isTextChatServiceOn = self.props.isTextChatServiceOn,
			showCaret = showCaret,
			isDistant = if isBorderlessBubbleChatEnabled() then not self.state.isInsideMaximizeDistance else nil,
			borderlessDistanceTransparency =
				if isBorderlessBubbleChatEnabled() then self.borderlessDistanceTransparency else nil,
		})
	elseif hasFilteredMessages then
		children.DistantBubble = Roact.createElement(ChatBubbleDistant, {
			fadingOut = not self.state.filteredMessages or #self.state.filteredMessages == 0,
			onFadeOut = self.onLastBubbleFadeOut,
			chatSettings = chatSettings,
			renderInsert = if v3 then renderInsert else nil,
			insertSize = vector2,
			clientSettings = clientSettings,
			showCaret = showCaret,
		})
	end

	local localPlayerStudsOffset = isLocalPlayer and chatSettings.LocalPlayerStudsOffset or Vector3.new(0, 1, 0.1)

	if FFlagExpChatUseProximityStore then
		return Roact.createElement("BillboardGui", {
			Adornee = adornee,
			Active = if GlobalFlags.AvatarChatEnabled
				then self.voiceTimedOutBinding:map(function(value)
					return self:shouldRenderPlayerButtonsNew(value)
				end)
				else mapped2:map(function(value)
					return value
				end),
			Size = UDim2.fromOffset(500, 200),
			SizeOffset = Vector2.new(0, 0.5),
			StudsOffset = localPlayerStudsOffset + Vector3.new(0, chatSettings.VerticalStudsOffset, 0),
			StudsOffsetWorldSpace = self.offset,
			ResetOnSpawn = false,
			MaxDistance = if isShowingBorderlessBubbleChat
				then Roact.joinBindings({
					renderDistance = self.renderDistanceBinding,
					borderlessDistanceTransparency = self.borderlessDistanceTransparency,
					borderlessBillboardMaxDistance = self.borderlessBillboardMaxDistance,
				}):map(function(data)
					if data.renderDistance or data.borderlessDistanceTransparency < 1 then
						return data.borderlessBillboardMaxDistance
					end
					return 0
				end)
				else self.renderDistanceBinding:map(function(value)
					return if value then math.huge else 0
				end),
		}, children)
	end
	return Roact.createElement("BillboardGui", {
		Adornee = adornee,
		Active = if GlobalFlags.AvatarChatEnabled then self:shouldRenderPlayerButtons() else v2,
		Size = UDim2.fromOffset(500, 200),
		SizeOffset = Vector2.new(0, 0.5),
		StudsOffset = localPlayerStudsOffset + Vector3.new(0, chatSettings.VerticalStudsOffset, 0),
		StudsOffsetWorldSpace = self.offset,
		ResetOnSpawn = false,
		MaxDistance = if isShowingBorderlessBubbleChat then self.borderlessBillboardMaxDistance else nil,
	}, children)
end

function BubbleChatBillboard:didUpdate(_, p)
	if FFlagExpChatUseProximityStore then
		if
			(not self.state.filteredMessages or #self.state.filteredMessages == 0)
			and not self.renderDistanceBinding:getValue()
		then
			self.onLastBubbleFadeOut()
		end
	elseif
		(not self.state.filteredMessages or #self.state.filteredMessages == 0)
		and not self.state.isInsideRenderDistance
	then
		self.onLastBubbleFadeOut()
	end

	if self.state.filteredMessages and #self.state.filteredMessages > 0 then
		self.isFadingOut = false
	end

	if FFlagExpChatUseProximityStore and self.state.voiceStateCounter ~= p.voiceStateCounter then
		self.setVoiceTimedOutBinding(false)
	end

	self:checkCounterForTimeout(p.voiceStateCounter)
end

function BubbleChatBillboard:didMount()
	self.isMounted = true

	if self.MessagesStore then
		self.messagesEffect = createEffect(function(p)
			local userId = self.props.userId
			if not userId and self.props.partOrModel then
				local partOrModelToMockUserId = self.MessagesStore.getPartOrModelToMockUserId(p)
				userId = partOrModelToMockUserId[self.props.partOrModel]
			end

			if userId then
				local options = self.MessagesStore.getUserBubbleMessages(userId)(p)

				local chatSettings
				if FFlagExpChatUseChatConfigStore then
					chatSettings = GetChatConfigurationStore(false).getBubbleChatSettings(p)
				else
					chatSettings = self.props.chatSettings
				end
				local maxBubbles = chatSettings.MaxBubbles
				local v = chatSettings.BubbleDuration * 1000
				local messages
				if isBorderlessBubbleChatEnabled() then
					messages = getDisplayedBubbleMessages(
						options,
						v,
						maxBubbles,
						getServerTimeNowMillis()
					)
				else
					messages = getRecentMessages(options, v, maxBubbles)
				end
				self:setState({ filteredMessages = messages })
			else
				self:setState({ filteredMessages = {} })
			end
		end)
	end

	if FFlagExpChatUseChatConfigStore then
		self.chatConfigEffect = createEffect(function(p)
			local chatConfigurationStore = GetChatConfigurationStore(false)
			local bubbleChatSettings = chatConfigurationStore.getBubbleChatSettings(p)
			self:setState({ savedChatSettings = bubbleChatSettings })
		end)
	end

	local verticalOffset = self:getVerticalOffset()
	self.offsetGoal = verticalOffset
	self.offsetMotor:setGoal(Otter.instant(verticalOffset))
	if FFlagExpChatUseAdorneeStore then
		local context = ExpChatShared.context
		local adorneeStore = context and context.adorneeStore
		local userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else -1
		if adorneeStore and self.props.userId and createEffect then
			self.adorneeEffect = createEffect(function(p)
				local effectiveAdornee = self:getEffectiveAdornee(p)
				self.updateAdorneeBinding(effectiveAdornee)
			end)

			if FFlagEasierUnmuting then
				local adornee = adorneeStore.getAdornee(userId)
				if adornee then
					self.localAdorneeEffect = createEffect(function(p)
						local result = adornee(p)
						self.updateLocalAdorneeBinding(result)
					end)
				end
			end
		end
	end

	if FFlagExpChatUseProximityStore and self.ProximityStore and self.props.userId then
		self.proximityEffect = createEffect(function(p)
			local result = self.ProximityStore.getUserProximityState(self.props.userId)(p)

			self.updateRenderDistanceBinding(result.isInsideRenderDistance)
			self.updateMaximizeDistanceBinding(result.isInsideMaximizeDistance)
		end)
	end

	self.heartbeatConn = RunService.Heartbeat:Connect(function(dt)
		if self.props.billboardUpdateFrequency > 0 then
			self.lastDistanceUpdate += dt
			if self.lastDistanceUpdate < self.props.billboardUpdateFrequency then
				return
			end
			self.lastDistanceUpdate = 0
		elseif not self.props.tests_skipHeartbeatCheck then
			if self.heartbeatCount < defineFastInt then
				self.heartbeatCount += 1
				return
			end

			self.heartbeatCount = 0
		end

		local adorneeInstance
		if FFlagExpChatUseAdorneeStore then
			adorneeInstance = getAdorneeInstance(
				self.adorneeBinding:getValue(),
				self.state.savedChatSettings.AdorneeName
			)
		else
			adorneeInstance = getAdorneeInstance(
				self.props.adornee or self.props.partOrModel,
				self.state.savedChatSettings.AdorneeName
			)
		end

		if currentCamera and adorneeInstance then
			local position
			if adorneeInstance:IsA("Attachment") then
				position = adorneeInstance.WorldPosition
			else
				position = adorneeInstance.Position
			end
			local distance = (currentCamera.CFrame.Position - position).Magnitude
			local isInsideRenderDistance = distance < self.state.savedChatSettings.MaxDistance
			local isInsideMaximizeDistance = distance < self.state.savedChatSettings.MinimizeDistance

			if FFlagExpChatUseProximityStore and self.ProximityStore then
				if
					not self._lastProximityState
					or self._lastProximityState.isInsideRenderDistance ~= isInsideRenderDistance
					or self._lastProximityState.isInsideMaximizeDistance ~= isInsideMaximizeDistance
				then
					self.ProximityStore.updateProximity(
						self.props.userId,
						isInsideRenderDistance,
						isInsideMaximizeDistance
					)

					self._lastProximityState = {
						isInsideRenderDistance = isInsideRenderDistance,
						isInsideMaximizeDistance = isInsideMaximizeDistance,
					}
				end
			elseif
				isInsideMaximizeDistance ~= self.state.isInsideMaximizeDistance
				or isInsideRenderDistance ~= self.state.isInsideRenderDistance
			then
				self:setState({
					isInsideRenderDistance = isInsideRenderDistance,
					isInsideMaximizeDistance = isInsideMaximizeDistance,
				})
			end

			if isBorderlessBubbleChatEnabled() then
				self:setBorderlessDistanceVisible(
					getBorderlessBubbleChatRenderDistance(self.state.savedChatSettings) > distance
				)
			end
		end

		local verticalOffset = self:getVerticalOffset()
		if math.abs(verticalOffset - self.offsetGoal) > 0.5 then
			self.offsetGoal = verticalOffset
			self.offsetMotor:setGoal(Otter.spring(verticalOffset, options))
		end

		local v =
			if isBorderlessBubbleChatEnabled() then getServerTimeNowMillis() else workspace:GetServerTimeNow() * 1000
		local v2 = self.state.savedChatSettings.BubbleDuration * 1000
		for _, filteredMessage in self.state.filteredMessages do
			local v3
			if isBorderlessBubbleChatEnabled() then
				v3 = getBubbleDurationInMillis(filteredMessage, v2)
			else
				v3 = v2
			end

			local millis
			if isBorderlessBubbleChatEnabled() then
				millis = getBubbleChatStartTimeMillis(filteredMessage)
			else
				millis = filteredMessage.timestamp.UnixTimestampMillis
			end
			if v3 <= v - millis then
				self:setState(function(p)
					local filteredMessages = {}
					for _, filteredMessage in ipairs(p.filteredMessages) do
						local v4
						if isBorderlessBubbleChatEnabled() then
							v4 = getBubbleDurationInMillis(filteredMessage, v2)
						else
							v4 = v2
						end

						local millis
						if isBorderlessBubbleChatEnabled() then
							millis = getBubbleChatStartTimeMillis(filteredMessage)
						else
							millis = filteredMessage.timestamp.UnixTimestampMillis
						end
						if v4 > v - millis then
							table.insert(filteredMessages, filteredMessage)
						end
					end
					return { filteredMessages = filteredMessages }
				end)
				return
			end
		end
	end)

	self:checkCounterForTimeout(nil)
end

function BubbleChatBillboard:willUnmount()
	result:trace("Unmounting billboards for {}", self.state.shortId)
	self.isMounted = false
	if self.characterConn then
		self.characterConn:Disconnect()
		self.characterConn = nil
	end
	if self.heartbeatConn then
		self.heartbeatConn:Disconnect()
		self.heartbeatConn = nil
	end
	if self.humanoidDiedConn then
		self.humanoidDiedConn:Disconnect()
		self.humanoidDiedConn = nil
	end
	if self.selfViewConnection then
		self.selfViewConnection:disconnect()
		self.selfViewConnection = nil
	end

	if self.adorneeEffect then
		self.adorneeEffect()
		self.adorneeEffect = nil
	end
	if self.localAdorneeEffect then
		self.localAdorneeEffect()
		self.localAdorneeEffect = nil
	end
	if FFlagExpChatUseProximityStore and self.proximityEffect then
		self.proximityEffect()
		self.proximityEffect = nil
	end

	if self.messagesEffect then
		self.messagesEffect()
		self.messagesEffect = nil
	end

	if FFlagExpChatUseChatConfigStore and self.chatConfigEffect then
		self.chatConfigEffect()
		self.chatConfigEffect = nil
	end

	if isBorderlessBubbleChatEnabled() then
		self:cancelBorderlessDistanceFade()
	end

	self.offsetMotor:destroy()
end

function BubbleChatBillboard.getDerivedStateFromProps(data, data2)
	local shortId = "..." .. string.sub(tostring(data.userId), -4)

	local voiceState
	local voiceStateCounter
	local voiceTimedOut
	if data2.lastVoiceState ~= data.voiceState then
		voiceStateCounter = (data2.voiceStateCounter or 0) + 1
		voiceTimedOut = false

		voiceState = data.voiceState
	end

	local filteredMessages = data2.filteredMessages

	local isShowingBorderlessBubbleChat
	if isBorderlessBubbleChatEnabled() then
		local filteredMessage = filteredMessages[#filteredMessages]
		if filteredMessage then
			isShowingBorderlessBubbleChat = isBorderlessBubbleChatMessage(filteredMessage)
		else
			isShowingBorderlessBubbleChat = data2.isShowingBorderlessBubbleChat == true
		end
	end
	return {
		savedChatSettings = data.chatSettings,
		shortId = shortId,
		filteredMessages = filteredMessages,
		voiceStateCounter = voiceStateCounter,
		voiceTimedOut = voiceTimedOut,
		lastVoiceState = voiceState,
		isShowingBorderlessBubbleChat = isShowingBorderlessBubbleChat,
	}
end

local function mapStateToProps(data, data2)
	local message = data.Messages.messagesBySenderId[data2.userId]
	local v = if message ~= nil then message[#message] else nil
	local userId = if Players.LocalPlayer then tostring(Players.LocalPlayer.UserId) else ""

	local settings
	if data2.isTextChatServiceOn then
		settings = if FFlagExpChatUseChatConfigStore
			then GetChatConfigurationStore(false).getBubbleChatSettings(false)
			else data.BubbleChatSettings
	else
		settings = getSettingsForMessage(data.LegacyBubbleChatSettings, v)
	end

	return {
		chatSettings = settings,
		adornee = if FFlagExpChatUseAdorneeStore then nil else data.Adornees[data2.userId] or data2.partOrModel,
		localAdornee = if FFlagExpChatUseAdorneeStore then nil
			elseif FFlagEasierUnmuting then data.Adornees[userId]
			else nil,

		clientSettings = data.ClientSettings,
		isVoiceUIVisible = data.Voice.isVoiceUIVisible,
	}
end

if FFlagExpChatUseAdorneeStore then
	local result2 = RoactRodux.connect(mapStateToProps)(BubbleChatBillboard)
	if defineFastFlag2 then
		return React.memo(result2)
	end
	return result2
end

if defineFastFlag2 then
	return React.memo(RoactRodux.connect(mapStateToProps)(BubbleChatBillboard))
end
return RoactRodux.connect(mapStateToProps)(BubbleChatBillboard)