local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local StarterGui = game:GetService("StarterGui")
local VRService = game:GetService("VRService")

local logger = require(script.Parent.Parent.Logger)(script.Name)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local Otter = require(CorePackages.Packages.Otter)

local BubbleChatList = require(script.Parent.BubbleChatList)
local ChatBubbleDistant = require(script.Parent.ChatBubbleDistant)
local VoiceBubble = require(script.Parent.VoiceBubble)
local VoiceIndicator = require(RobloxGui.Modules.VoiceChat.Components.VoiceIndicator)
local Types = require(script.Parent.Parent.Types)
local Constants = require(script.Parent.Parent.Constants)
local getSettingsForMessage = require(script.Parent.Parent.Helpers.getSettingsForMessage)
local selfViewVisibilityUpdatedSignal = require(RobloxGui.Modules.SelfView.selfViewVisibilityUpdatedSignal)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local VoiceChatConstants = require(RobloxGui.Modules.VoiceChat.Constants)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local GetFFlagMicConnectingToast = require(RobloxGui.Modules.Flags.GetFFlagMicConnectingToast)
local GetFFlagBubbleChatInexistantAdorneeFix = require(RobloxGui.Modules.Flags.GetFFlagBubbleChatInexistantAdorneeFix)
local publicApi = require(RobloxGui.Modules.SelfView.publicApi)

local defineFastInt = game:DefineFastInt("BubbleVoiceTimeoutMillis", 1000)

local defineFastFlag = game:DefineFastFlag("DebugAllowControlButtonsNoVoiceChat", false)

local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper
local defineFastFlag2 = game:DefineFastFlag("EasierUnmuting3", false)
local defineFastFlag3 = game:DefineFastFlag("EasierUnmutingBasedOnCamera", false)
local defineFastFlag4 = game:DefineFastFlag("EasierUnmutingHideIfMuted", false)
local defineFastInt2 = game:DefineFastInt("EasierUnmutingDisplayDistance", 20)
local defineFastString = game:DefineFastString("EasierUnmutingIXPLayerName", "Voice.UserAgency")
local defineFastString2 = game:DefineFastString("EasierUnmutingIXPLayerValue", "VoiceUserAgencyEnabled")

local BubbleChatBillboard = Roact.PureComponent:extend("BubbleChatBillboard")

local options = {
	dampingRatio = 1,
	frequency = 4,
}

BubbleChatBillboard.validateProps = t.strictInterface({
	userId = t.string,
	onFadeOut = t.optional(t.callback),
	voiceEnabled = t.optional(t.boolean),
	bubbleChatEnabled = t.optional(t.boolean),

	chatSettings = Types.IChatSettings,
	messageIds = t.optional(t.array(t.string)),
	lastMessage = t.optional(Types.IMessage),
	voiceState = t.optional(t.string),
})

function getEasierUnmutingDistance(position)
	if not position then
		return nil
	end
	local humanoidRootPart = Players.LocalPlayer
		and Players.LocalPlayer.Character
		and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	local cframePosition = humanoidRootPart and humanoidRootPart.CFrame and humanoidRootPart.CFrame.Position

	local position2 = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position

	if defineFastFlag3 or not cframePosition then
		if not position2 then
			return nil
		end

		return (position - position2).Magnitude
	end

	return (position - cframePosition).Magnitude
end

function BubbleChatBillboard:init()
	local selfViewIsOpenAndVisible = publicApi.getSelfViewIsOpenAndVisible()
	local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.SelfView)

	self:setState({
		adornee = nil,
		isInsideRenderDistance = false,
		isInsideMaximizeDistance = false,
		savedChatSettings = self.props.chatSettings,
		voiceTimedOut = false,
		voiceStateCounter = 0,
		lastVoiceState = nil,
		selfViewOpen = selfViewIsOpenAndVisible,
		selfViewEnabled = coreGuiEnabled,
		isInsideEasierUnmutingDistance = if defineFastFlag2 then false else nil,
		isMuted = if defineFastFlag2 and defineFastFlag4 then false else nil,
		isInEasierUnmutingTreatment = if defineFastFlag2 then false else nil,
		haveLoggedUserExposure = if defineFastFlag2 then false else nil,
	})

	self.isMounted = false
	self.offset, self.updateOffset = Roact.createBinding(Vector3.new())
	self.offsetMotor = Otter.createSingleMotor(0)
	self.offsetMotor:onStep(function(y)
		self.updateOffset(Vector3.new(0, y, 0))
	end)
	self.offsetGoal = 0

	function self.onSelfViewVisibilityUpdated()
		self:setState({
			selfViewOpen = publicApi.getSelfViewIsOpenAndVisible(),
		})
	end

	function self.onLastBubbleFadeOut()
		if self.props.onFadeOut and not self.isFadingOut then
			self.isFadingOut = true
			self.props.onFadeOut(self.props.userId)
		end

		if self.state.hasMessage and self.isMounted then
			self:setState({ hasMessage = false })
		end
	end

	if self.props.voiceEnabled then
		local onClicked = if self.props.userId == tostring(Players.LocalPlayer.UserId)
			then function()
				if self.props.voiceState == Constants.VOICE_STATE.ERROR then
					default:RejoinPreviousChannel()
				elseif GetFFlagMicConnectingToast() and self.props.voiceState == Constants.VOICE_STATE.CONNECTING then
					default:ShowVoiceChatLoadingMessage()
				else
					default:ToggleMic("LegacyBubbleChat")
				end
			end
			else function()
				default:ToggleMutePlayer(
					tonumber(self.props.userId),
					if self:isShowingDueToEasierUnmuting() then VoiceChatConstants.VOICE_CONTEXT_TYPE.EASIER_UNMUTING else VoiceChatConstants.VOICE_CONTEXT_TYPE.BUBBLE_CHAT
				)
			end

		local userId = self.props.userId

		local iconStyle = userId ~= tostring(Players.LocalPlayer.UserId) and "SpeakerDark" or "MicDark"

		function self.renderInsert()
			return Roact.createElement(VoiceIndicator, {
				onClicked = onClicked,
				userId = userId,
				iconStyle = iconStyle,
			})
		end

		self.insertSize = Vector2.new(28, 28)
	end

	function self.onCoreGuiChanged()
		local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.SelfView)
		if self.state.selfViewOpen ~= coreGuiEnabled then
			self:setState({ selfViewOpen = coreGuiEnabled })
		end
	end

	self.selfViewVisibilityUpdatedSignal = selfViewVisibilityUpdatedSignal:connect(function()
		self:setState({
			selfViewOpen = publicApi.getSelfViewIsOpenAndVisible(),
		})
	end)

	if defineFastFlag2 then
		local success, result = pcall(function()
			return IXPServiceWrapper:GetLayerData(defineFastString)
		end)

		if success and result and result[defineFastString2] then
			self:setState({ isInEasierUnmutingTreatment = true })
		end
	end

	if defineFastFlag2 and self.state.isInEasierUnmutingTreatment and defineFastFlag4 then
		self.participantsUpdateConnection = default.participantsUpdate.Event:Connect(
			function(byUserId)
				local entry = byUserId[self.props.userId]

				if not entry then
					return
				end

				if entry.isMuted ~= self.state.isMuted then
					self:setState({ isMuted = entry.isMuted })
				end
			end
		)
	end
end

function BubbleChatBillboard:isShowingDueToEasierUnmuting()
	return defineFastFlag2
		and self.state.isInEasierUnmutingTreatment
		and self.props.voiceState == Constants.VOICE_STATE.LOCAL_MUTED
		and self.state.isInsideEasierUnmutingDistance
		and not (defineFastFlag4 and self.state.isMuted)
end

function BubbleChatBillboard:checkCounterForTimeout(voiceStateCounter)
	if
		self.props.userId ~= tostring(Players.LocalPlayer.UserId)
		and self.state.lastVoiceState ~= Constants.VOICE_STATE.TALKING
		and self.state.voiceStateCounter ~= voiceStateCounter
	then
		local stateVoiceStateCounter = self.state.voiceStateCounter
		delay(defineFastInt / 1000, function()
			if self.state.voiceStateCounter == stateVoiceStateCounter and self.isMounted then
				self:setState({ voiceTimedOut = true })
			end
		end)
	end
end

function BubbleChatBillboard:checkCounterForTimeoutWithEasierUnmuting(p)
	local voiceStateCounter = if p then p.voiceStateCounter else nil

	if not defineFastFlag2 or not self.state.isInEasierUnmutingTreatment then
		return self:checkCounterForTimeout(voiceStateCounter)
	end

	local flag = self.props.userId ~= tostring(Players.LocalPlayer.UserId)
	local flag2 = self.state.voiceStateCounter ~= voiceStateCounter
	local flag3 = self.state.lastVoiceState ~= Constants.VOICE_STATE.TALKING
		and self.state.lastVoiceState ~= Constants.VOICE_STATE.LOCAL_MUTED

	if flag and flag2 and flag3 then
		local stateVoiceStateCounter = self.state.voiceStateCounter

		delay(defineFastInt / 1000, function()
			if self.state.voiceStateCounter == stateVoiceStateCounter and self.isMounted then
				self:setState({ voiceTimedOut = true })
			end
		end)
	end
end

function BubbleChatBillboard:didMount()
	self.isMounted = true
	local adornee = self.props.lastMessage and self.props.lastMessage.adornee
	self:setState({ adornee = adornee })

	local verticalOffset = self:getVerticalOffset(adornee)
	self.offsetGoal = verticalOffset
	self.offsetMotor:setGoal(Otter.instant(verticalOffset))

	local player
	if adornee then
		player = Players:GetPlayerFromCharacter(adornee)
	elseif tonumber(self.props.userId) then
		player = Players:GetPlayerByUserId(self.props.userId)
	end

	if player then
		if player.Character then
			coroutine.wrap(function()
				self:onCharacterAdded(player, player.Character)
			end)()
		end
		self.characterConn = player.CharacterAdded:Connect(function(character)
			self:onCharacterAdded(player, character)
		end)
	end

	self.heartbeatConn = RunService.Heartbeat:Connect(function()
		local attachment = self:getAdorneeInstance(self.state.adornee)
		if workspace.CurrentCamera and attachment then
			local position = attachment:IsA("Attachment") and attachment.WorldPosition or attachment.Position
			local distance = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
			local isInsideRenderDistance = distance < self.state.savedChatSettings.MaxDistance
			local isInsideMaximizeDistance = distance < self.state.savedChatSettings.MinimizeDistance
			local isInsideEasierUnmutingDistance = false

			if defineFastFlag2 and self.state.isInEasierUnmutingTreatment then
				local easierUnmutingDistance = getEasierUnmutingDistance(position)

				if easierUnmutingDistance ~= nil then
					isInsideEasierUnmutingDistance = easierUnmutingDistance < defineFastInt2
				end
			end

			if
				isInsideMaximizeDistance ~= self.state.isInsideMaximizeDistance
				or isInsideRenderDistance ~= self.state.isInsideRenderDistance
				or defineFastFlag2
					and self.state.isInEasierUnmutingTreatment
					and isInsideEasierUnmutingDistance ~= self.state.isInsideEasierUnmutingDistance
			then
				self:setState({
					isInsideRenderDistance = isInsideRenderDistance,
					isInsideMaximizeDistance = isInsideMaximizeDistance,
					isInsideEasierUnmutingDistance = isInsideEasierUnmutingDistance,
				})
			end
		end

		local verticalOffset = self:getVerticalOffset(self.state.adornee)
		if math.abs(verticalOffset - self.offsetGoal) > Constants.BILLBOARD_OFFSET_EPSILON then
			self.offsetGoal = verticalOffset
			self.offsetMotor:setGoal(Otter.spring(verticalOffset, options))
		end
	end)

	if defineFastFlag2 and self.state.isInEasierUnmutingTreatment then
		self:checkCounterForTimeoutWithEasierUnmuting(nil)
	else
		self:checkCounterForTimeout(nil)
	end
end

function BubbleChatBillboard:willUnmount()
	logger:trace("Unmounting billboards for {}", self.state.shortId)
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
	self.offsetMotor:destroy()

	if self.selfViewVisibilityUpdatedSignal then
		self.selfViewVisibilityUpdatedSignal:disconnect()
		self.selfViewVisibilityUpdatedSignal = nil
	end
	if
		defineFastFlag2
		and self.state.isInEasierUnmutingTreatment
		and defineFastFlag4
		and self.participantsUpdateConnection
	then
		self.participantsUpdateConnection:Disconnect()
		self.participantsUpdateConnection = nil
	end
end

local function waitForFirst(...)
	local bindableEvent = Instance.new("BindableEvent")
	local args = { ... }

	local function fire(...)
		for i = 1, #args do
			args[i]:Disconnect()
		end

		return bindableEvent:Fire(...)
	end

	for i = 1, #args do
		args[i] = args[i]:Connect(fire)
	end

	return bindableEvent.Event:Wait()
end

local function findFirstChildByNameAndClass(character, name, className)
	for _, child in ipairs(character:GetChildren()) do
		if child.Name == name and child:IsA(className) then
			return child
		end
	end
end

function BubbleChatBillboard:onCharacterAdded(player, character)
	if not character.Parent then
		waitForFirst(character.AncestryChanged, player.CharacterAdded)
	end
	if player.Character ~= character or not character.Parent then
		logger:debug("Mismatched or unparented character in onCharacterAdded for {}", self.state.shortId)
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	while character:IsDescendantOf(game) and not humanoid do
		waitForFirst(character.ChildAdded, character.AncestryChanged, player.CharacterAdded)
		humanoid = character:FindFirstChildOfClass("Humanoid")
	end

	if player.Character ~= character or not character:IsDescendantOf(game) then
		logger:debug("Mismatched or unparented character in onCharacterAdded for {}", self.state.shortId)
		return
	end

	local part

	if GetFFlagBubbleChatInexistantAdorneeFix() then
		part = character.PrimaryPart
	else
		part = character:FindFirstChild("HumanoidRootPart")
	end
	while character:IsDescendantOf(game) and not part do
		waitForFirst(character.ChildAdded, character.AncestryChanged, player.CharacterAdded)
		if GetFFlagBubbleChatInexistantAdorneeFix() then
			part = character.PrimaryPart
		else
			part = character:FindFirstChild("HumanoidRootPart")
		end
	end

	if part and character:IsDescendantOf(game) and player.Character == character and self.isMounted then
		local firstChild = findFirstChildByNameAndClass(character, "Head", "BasePart")
		self:setState({
			adornee = humanoid.Health == 0 and firstChild or character,
		})

		if self.humanoidDiedConn then
			self.humanoidDiedConn:Disconnect()
			self.humanoidDiedConn = nil
		end
		self.humanoidDiedConn = humanoid.Died:Connect(function()
			self:setState({
				adornee = findFirstChildByNameAndClass(character, "Head", "BasePart") or character,
			})
		end)
	end
end

function BubbleChatBillboard:getVerticalOffset(instance)
	if instance and instance:IsA("Model") then
		local cframe, size = instance:GetBoundingBox()
		local part = self:getAdorneeInstance(instance)
		if not part then
			return size.Y / 2
		elseif part:IsA("BasePart") then
			local localPoint = cframe:PointToObjectSpace(part.Position)
			return size.Y / 2 - localPoint.Y
		end
		return 0
	elseif instance and instance:IsA("BasePart") then
		return instance.Size.Y / 2
	end
	return 0
end

function BubbleChatBillboard:getAdorneeInstance(instance)
	if not instance then
		return
	elseif instance:IsA("Model") then
		local instance2 = instance:FindFirstChild(self.state.savedChatSettings.AdorneeName, true)
		if GetFFlagBubbleChatInexistantAdorneeFix() then
			instance2 = instance2 or instance.PrimaryPart
		end
		if not instance2 or instance2:IsA("BasePart") or instance2:IsA("Attachment") then
			return instance2
		end
	elseif instance:IsA("BasePart") or instance:IsA("Attachment") then
		return instance
	end
end

function BubbleChatBillboard:getRenderVoiceAndCameraBubble()
	if not self.props.voiceEnabled and not defineFastFlag then
		return false
	end

	local flag = self.props.userId == tostring(Players.LocalPlayer.UserId)
	if flag then
		if VRService.VREnabled or Enabled() then
			return false
		end

		return not self.state.selfViewOpen
	end

	return self.props.voiceEnabled and not self.state.voiceTimedOut
end

function BubbleChatBillboard:shouldRenderCarat()
	return self.props.chatSettings.TailVisible and not self:getRenderVoiceAndCameraBubble()
end

function BubbleChatBillboard:render()
	local adorneeInstance = self:getAdorneeInstance(self.state.adornee)
	local flag = self.props.userId == tostring(Players.LocalPlayer.UserId)
	local savedChatSettings = self.state.savedChatSettings

	if not adorneeInstance then
		logger:trace("No adornee for {}", self.state.shortId)
		return
	end

	if not self.state.isInsideRenderDistance then
		logger:trace("Not in range for {}", self.state.shortId)
		return
	end

	if
		defineFastFlag2
		and self.state.isInEasierUnmutingTreatment
		and self.props.voiceState == Constants.VOICE_STATE.LOCAL_MUTED
		and (not self.state.isInsideEasierUnmutingDistance or defineFastFlag4 and self.state.isMuted)
	then
		logger:trace("Unmute toggle not applicable for {}", self.state.shortId)
		return
	end

	local children = {}

	local active = self.props.voiceEnabled and not self.state.voiceTimedOut

	if (VRService.VREnabled or Enabled()) and flag then
		active = false
	end

	if active and (not self.props.bubbleChatEnabled or not self.props.messageIds or #self.props.messageIds == 0) then
		children.VoiceBubble = Roact.createElement(VoiceBubble, {
			chatSettings = savedChatSettings,
			renderInsert = self.renderInsert,
			insertSize = self.insertSize,
			isDistant = not self.state.isInsideMaximizeDistance,
		})
	end

	if self.state.hasMessage then
		if self.state.isInsideMaximizeDistance then
			children.BubbleChatList = Roact.createElement(BubbleChatList, {
				userId = self.props.userId,
				isVisible = self.state.isInsideMaximizeDistance,
				onLastBubbleFadeOut = self.onLastBubbleFadeOut,
				chatSettings = savedChatSettings,
				renderFirstInsert = if active then self.renderInsert else nil,

				insertSize = self.insertSize,
				showCarat = self:shouldRenderCarat(),
			})
		else
			children.DistantBubble = Roact.createElement(ChatBubbleDistant, {
				fadingOut = not self.props.messageIds or #self.props.messageIds == 0,
				onFadeOut = self.onLastBubbleFadeOut,
				chatSettings = savedChatSettings,
				renderInsert = active and self.renderInsert,
				insertSize = self.insertSize,
			})
		end
	end

	local localPlayerStudsOffset = flag and savedChatSettings.LocalPlayerStudsOffset or Vector3.new(0, 1, 0.1)
	return Roact.createElement("BillboardGui", {
		Adornee = adorneeInstance,
		Active = active,
		Size = UDim2.fromOffset(500, 200),
		SizeOffset = Vector2.new(0, 0.5),
		StudsOffset = localPlayerStudsOffset + Vector3.new(0, savedChatSettings.VerticalStudsOffset, 0),
		StudsOffsetWorldSpace = self.offset,
		ResetOnSpawn = false,
	}, children)
end

function BubbleChatBillboard:didUpdate(_, p)
	if (not self.props.messageIds or #self.props.messageIds == 0) and not self.state.isInsideRenderDistance then
		self.onLastBubbleFadeOut()
	end

	if self.props.messageIds and #self.props.messageIds > 0 then
		self.isFadingOut = false
	end

	if defineFastFlag2 and self.state.isInEasierUnmutingTreatment then
		self:checkCounterForTimeoutWithEasierUnmuting(p)
	else
		self:checkCounterForTimeout(p.voiceStateCounter)
	end

	local flag = self.props.userId == tostring(Players.LocalPlayer.UserId)

	if
		defineFastFlag2
		and flag
		and not self.state.haveLoggedUserExposure
		and (
			self.props.voiceState == Constants.VOICE_STATE.INACTIVE
			or self.props.voiceState == Constants.VOICE_STATE.TALKING
			or self.props.voiceState == Constants.VOICE_STATE.MUTED
		)
	then
		IXPServiceWrapper:LogUserLayerExposure(defineFastString)
		self:setState({ haveLoggedUserExposure = true })
	end
end

function BubbleChatBillboard.getDerivedStateFromProps(data, data2)
	local shortId = "..." .. string.sub(tostring(data.userId), -4)

	local hasMessage = not data2.hasMessage and data.messageIds and #data.messageIds > 0

	local voiceState
	local voiceStateCounter
	local voiceTimedOut
	if data2.lastVoiceState ~= data.voiceState then
		voiceStateCounter = (data2.voiceStateCounter or 0) + 1
		voiceTimedOut = false

		voiceState = data.voiceState
	end

	return {
		hasMessage = hasMessage or nil,
		savedChatSettings = data.lastMessage and data.chatSettings,
		shortId = shortId,
		voiceStateCounter = voiceStateCounter,
		voiceTimedOut = voiceTimedOut,
		lastVoiceState = voiceState,
	}
end

local function mapStateToProps(data, p)
	local messageIds = data.userMessages[p.userId]
	local messageId = messageIds and #messageIds >= 1 and messageIds[#messageIds]
	local lastMessage = messageId and data.messages[messageId]
	local voiceState = data.voiceState[p.userId]
	return {
		chatSettings = getSettingsForMessage(data.chatSettings, lastMessage),
		messageIds = messageIds,
		lastMessage = lastMessage,
		voiceState = voiceState,
	}
end

return RoactRodux.connect(mapStateToProps)(BubbleChatBillboard)