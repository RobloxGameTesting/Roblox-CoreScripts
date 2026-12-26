local Players = game:GetService("Players")
local VoiceChatService = game:GetService("VoiceChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local IXPServiceWrapper = require(ExpChat.IXPServiceWrapper)

local ExpChatShared = require(parent.ExpChatShared)
local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local Dictionary = require(parent.llama).Dictionary
local None = require(parent.llama).None
local SharedFlags = require(parent.SharedFlags)

local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local BubbleChat = script:FindFirstAncestor("BubbleChat")

local withSignalsData = require(script.Parent.withSignalsData)

local Config = require(ExpChat.Config)
local Permissions = Config.Permissions
local GlobalFlags = require(ExpChat.GlobalFlags)
local getFFlagUseCharacterStore = ExpChatShared.Flags.getFFlagUseCharacterStore

local defineFastFlag = game:DefineFastFlag("ExpChatRemoveBubbleChatAppUserMessagesState", false)
local defineFastFlag2 = game:DefineFastFlag("MemoizeBubbleChatApp", false)
local GetFFlagExpChatUseVoiceParticipantsStore = SharedFlags.GetFFlagExpChatUseVoiceParticipantsStore

local defineFastFlag3 = game:DefineFastFlag("ExpChatBubbleChatRerenderOnAncestryChange", false)

local BubbleChatApp = Roact.PureComponent:extend("BubbleChatApp")

local GetFStringVoicePerformanceIXPLayerName = require(ExpChat.Flags.GetFStringVoicePerformanceIXPLayerName)

local defineFastString = game:DefineFastString("BillboardUpdateFrequencyIXPLayerValue", "BillboardUpdateFrequency")
local BillboardGui = require(BubbleChat.BillboardGui)

if not defineFastFlag then
	function BubbleChatApp.getDerivedStateFromProps(props, p)
		return {
			userMessages = Dictionary.join(p.userMessages or {}, props.userMessages),
		}
	end
end

function BubbleChatApp:init()
	result:debug("Initializing")
	self:setState({
		userMessages = if defineFastFlag then nil else {},
		localPlayerVoiceEnabled = false,
		billboardUpdateFrequency = -1,
	})

	function self.onBillboardFadeOut(key)
		if not defineFastFlag then
			self:setState({
				userMessages = Dictionary.join(self.state.userMessages, { [key] = None }),
			})
		end
	end

	function self.setCameraPermissionStateFromControl(hasCameraPermissions: boolean)
		self:setState({ hasCameraPermissions = hasCameraPermissions })
	end

	if defineFastFlag3 then
		self.isMounted = false
		self.ancestryConnections = {}
		function self.onTrackedAncestryChanged()
			if self.isMounted then
				self:setState(function(p)
					return { ancestryRerenderToken = (p.ancestryRerenderToken or 0) + 1 }
				end)
			end
		end
	end

	local success, result2 = pcall(function()
		return IXPServiceWrapper:GetLayerData(GetFStringVoicePerformanceIXPLayerName())
	end)

	if success and result2 and result2[defineFastString] then
		self:setState({ billboardUpdateFrequency = result2[defineFastString] })
	end
end

function BubbleChatApp:getPermissions()
	local function fn(hasCameraPermissions, hasMicPermissions)
		self:setState({
			hasCameraPermissions = hasCameraPermissions,
			hasMicPermissions = hasMicPermissions,
		})
	end

	if self.props.getPermissions then
		self.props.getPermissions(fn)
	end
end

function BubbleChatApp:getMicPermission()
	local function fn(_, hasMicPermissions)
		self:setState({ hasMicPermissions = hasMicPermissions })
	end

	if self.props.getPermissions then
		self.props.getPermissions(fn, Permissions.MICROPHONE_ACCESS)
	end
end

function BubbleChatApp:getCameraPermissionWithoutRequest()
	local function fn(hasCameraPermissions, _)
		self:setState({ hasCameraPermissions = hasCameraPermissions })
	end

	if self.props.getPermissions then
		self.props.getPermissions(fn, Permissions.CAMERA_ACCESS, true)
	end
end

function BubbleChatApp:updateTrackedAncestryConnections()
	local set = {}
	if self.props.characters then
		for _, character in pairs(self.props.characters) do
			if character then
				set[character] = true
			end
		end
	end
	if self.props.mockUserIdToPartOrModel then
		for _, partOrModel in pairs(self.props.mockUserIdToPartOrModel) do
			if partOrModel then
				set[partOrModel] = true
			end
		end
	end

	for k in pairs(set) do
		if not self.ancestryConnections[k] then
			self.ancestryConnections[k] = k.AncestryChanged:Connect(self.onTrackedAncestryChanged)
		end
	end

	for k, ancestryConnection in pairs(self.ancestryConnections) do
		if not set[k] then
			ancestryConnection:Disconnect()
			self.ancestryConnections[k] = nil
		end
	end
end

function BubbleChatApp:didMount()
	if defineFastFlag3 then
		self.isMounted = true
		self:updateTrackedAncestryConnections()
	end

	if GlobalFlags.AvatarChatEnabled or GlobalFlags.ChromeEnabled then
		if self.props.isVoiceServiceInitialized then
			self.props.isVoiceServiceInitialized()
				:andThen(function()
					self:getMicPermission()
				end)
				:catch(function()
					result:debug("VoiceChatServiceManager failed to initialize inside TextChatService bubblechat")
				end)
		else
			self:getMicPermission()
		end
		self:getCameraPermissionWithoutRequest()
	end

	task.spawn(function()
		local success, result2 = pcall(function()
			if Players.LocalPlayer then
				return VoiceChatService:IsVoiceEnabledForUserIdAsync(Players.LocalPlayer.UserId)
			end
			return false
		end)

		if not success then
			result:debug("Unable to get voice enabled status: ", result2)
		elseif result2 then
			self:setState({ localPlayerVoiceEnabled = true })

			IXPServiceWrapper:LogUserLayerExposure(GetFStringVoicePerformanceIXPLayerName())
		end
	end)
end

function BubbleChatApp:didUpdate()
	if defineFastFlag3 then
		self:updateTrackedAncestryConnections()
	end
end

function BubbleChatApp:willUnmount()
	if defineFastFlag3 then
		self.isMounted = false
		for k, ancestryConnection in pairs(self.ancestryConnections) do
			ancestryConnection:Disconnect()
			self.ancestryConnections[k] = nil
		end
	end
end

function BubbleChatApp:render()
	local dict = {}
	if self.props.characters then
		for k, character in pairs(self.props.characters) do
			if character and character:IsDescendantOf(workspace) then
				dict[k] = false
			end
		end
	end

	if self.props.mockUserIdToPartOrModel then
		for k, partOrModel in pairs(self.props.mockUserIdToPartOrModel) do
			if partOrModel and partOrModel:IsDescendantOf(workspace) then
				dict[k] = false
			end
		end
	end

	if self.props.voiceParticipants then
		for k, voiceParticipant in pairs(self.props.voiceParticipants) do
			if voiceParticipant ~= "Hidden" then
				dict[k] = true
			end
		end
	end

	if GlobalFlags.AvatarChatEnabled and self.state.hasCameraPermissions and Players.LocalPlayer then
		dict[tostring(Players.LocalPlayer.UserId)] = true
	end

	return Roact.createElement(
		"ScreenGui",
		{ ResetOnSpawn = false },
		Dictionary.map(dict, function(p, userId)
			return Roact.createElement(BillboardGui, {
				userId = userId,
				onFadeOut = self.onBillboardFadeOut,
				voiceEnabled = self.props.voiceEnabled and p,
				getIconVoiceIndicator = self.props.getIconVoiceIndicator,
				onClickedVoiceIndicator = self.props.onClickedVoiceIndicator,
				onClickedCameraIndicator = self.props.onClickedCameraIndicator,
				selfViewListenerChanged = self.props.selfViewListenerChanged,
				hasCameraPermissions = self.state.hasCameraPermissions,
				hasMicPermissions = self.state.hasMicPermissions,
				displayCameraDeniedToast = self.props.displayCameraDeniedToast,
				isCamEnabledForUserAndPlace = self.props.isCamEnabledForUserAndPlace,
				isCameraOnlyUser = self.props.isCameraOnlyUser,
				setCameraPermissionStateFromControl = self.setCameraPermissionStateFromControl,
				getPermissions = self.props.getPermissions,
				voiceState = self.props.voiceParticipants[userId],
				partOrModel = self.props.mockUserIdToPartOrModel[userId],
				isTextChatServiceOn = self.props.isTextChatServiceOn,
				billboardUpdateFrequency = self.state.billboardUpdateFrequency,
			}), "BubbleChat_" .. userId
		end)
	)
end

local function mapStateToProps(data, p)
	local mockUserIdToPartOrModel = data.Messages.mockUserIdToPartOrModel
	if p.mockUserIdToPartOrModel then
		mockUserIdToPartOrModel = p.mockUserIdToPartOrModel
	else
		local context = ExpChatShared.context
		local messagesStore = context and context.messagesStore
		if messagesStore then
			mockUserIdToPartOrModel = messagesStore.getMockUserIdToPartOrModel(false)
		end
	end

	return {
		userMessages = if defineFastFlag then nil else data.Messages.messagesBySenderId,
		voiceEnabled = data.Voice.isEnabled,
		characters = if getFFlagUseCharacterStore() then nil else data.Players.charactersByUserId,
		voiceParticipants = if GetFFlagExpChatUseVoiceParticipantsStore() then nil else data.Voice.participants,
		mockUserIdToPartOrModel = mockUserIdToPartOrModel,
	}
end

if getFFlagUseCharacterStore() or GetFFlagExpChatUseVoiceParticipantsStore() then
	local result2 = RoactRodux.connect(mapStateToProps)(BubbleChatApp)
	if defineFastFlag2 then
		return (React.memo(withSignalsData(result2)))
	end
	return (withSignalsData(result2))
end
if defineFastFlag2 then
	return (React.memo(RoactRodux.connect(mapStateToProps)(BubbleChatApp)))
end
return (RoactRodux.connect(mapStateToProps)(BubbleChatApp))