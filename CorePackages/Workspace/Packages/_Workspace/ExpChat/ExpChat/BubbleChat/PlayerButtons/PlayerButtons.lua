local FaceAnimatorService = game:GetService("FaceAnimatorService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local ReactUtils = require(parent.ReactUtils)
local Dictionary = require(parent.llama).Dictionary
local SharedFlags = require(parent.SharedFlags)

local EventConnection = ReactUtils.EventConnection

local Config = require(ExpChat.Config)
local AvatarChatUISettings = Config.AvatarChatUISettings
local Permissions = Config.Permissions
local GlobalFlags = require(ExpChat.GlobalFlags)
local FFlagExpChatUseProximityStore = SharedFlags.FFlagExpChatUseProximityStore
local ReactIs = if FFlagExpChatUseProximityStore then require(parent.ReactIs) else nil

local ControlBubble = require(script.Parent.ControlBubble)
local GetFFlagExpChatEnableVoiceReverseNudge = require(ExpChat.Flags.GetFFlagExpChatEnableVoiceReverseNudge)

local GetFFlagExpChatUseVoiceParticipantsStore = SharedFlags.GetFFlagExpChatUseVoiceParticipantsStore

local defineFastFlag = game:DefineFastFlag("PreventMicToggleIfGameConsumedEvent", false)

local PlayerButtons = Roact.PureComponent:extend("PlayerButtons")

PlayerButtons.defaultProps = { LayoutOrder = 1 }

function PlayerButtons:init()
	self:setState({
		cameraEnabled = if FaceAnimatorService
			then FaceAnimatorService:IsStarted() and FaceAnimatorService.VideoAnimationEnabled
			else false,
	})

	function self.toggleMic(flag, p)
		if defineFastFlag and flag then
			return
		end

		self.props.onClickedVoiceIndicator(
			self.props.userId,
			if GetFFlagExpChatUseVoiceParticipantsStore() then p else self.props.voiceState
		)
	end

	function self.onVideoButtonPressed()
		if self.props.hasCameraPermissions then
			self:toggleVideo()
		else
			local function fn(cameraPermissionStateFromControl, _)
				if cameraPermissionStateFromControl then
					self:toggleVideo()
					if self.props.setCameraPermissionStateFromControl then
						self.props.setCameraPermissionStateFromControl(cameraPermissionStateFromControl)
					end
				elseif self.props.displayCameraDeniedToast then
					self.props.displayCameraDeniedToast()
				end
			end
			if self.props.getPermissions then
				self.props.getPermissions(fn, Permissions.CAMERA_ACCESS)
			end
		end
	end

	function self.toggleVideo()
		self.props.onClickedCameraIndicator()
	end

	function self.updateVideo()
		self:setState({ cameraEnabled = FaceAnimatorService.VideoAnimationEnabled })
	end
end

function PlayerButtons:shouldShowCameraIndicator()
	return self.props.isLocalPlayer and self:getCameraButtonVisibleAtMount()
end

function PlayerButtons:shouldShowMicOffIndicator(): boolean
	if self.props.isLocalPlayer then
		local isMuted = self.props.voiceState == "Muted" or self.props.voiceState == "LOCAL_MUTED"
		if GlobalFlags.JoinWithoutMicPermissions then
			return isMuted
		end
		return isMuted or not self.props.hasMicPermissions
	end

	return false
end

function PlayerButtons:getCameraButtonVisibleAtMount()
	if self.props.isCameraOnlyUser and self.props.isCameraOnlyUser() then
		return false
	end

	if self.props.isCamEnabledForUserAndPlace then
		return self.props.isCamEnabledForUserAndPlace()
	end

	return false
end

function PlayerButtons:render()
	local hasMicPermissions = self.props.hasMicPermissions or self.props.voiceEnabled
	if GlobalFlags.JoinWithoutMicPermissions then
		hasMicPermissions = self.props.voiceEnabled
	end
	local shouldShowCameraIndicator = self:shouldShowCameraIndicator()
	local shouldShowMicOffIndicator = not GetFFlagExpChatUseVoiceParticipantsStore()
		and self:shouldShowMicOffIndicator()

	local v = shouldShowCameraIndicator and hasMicPermissions
	local chatSettings = self.props.chatSettings

	local iconCornerRadiusOffset = v and AvatarChatUISettings.DoubleIconCornerRadiusOffset
		or AvatarChatUISettings.SingleIconCornerRadiusOffset
	local iconButtonSize = v and AvatarChatUISettings.DoubleIconButtonSize or AvatarChatUISettings.SingleIconButtonSize

	local iconStyle = self.props.isLocalPlayer and "microphone" or "speaker"

	local iconAssetName = self.state.cameraEnabled
		and self:getCameraButtonVisibleAtMount()
		and "icons/controls/voice/video_on_light"
		or "icons/controls/voice/video_off_light"

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, AvatarChatUISettings.FrameHeight),
		LayoutOrder = self.props.LayoutOrder,
		BackgroundTransparency = chatSettings.BackgroundTransparency,
		BackgroundColor3 = chatSettings.BackgroundColor3,
		Visible = if FFlagExpChatUseProximityStore and ReactIs.isBinding(self.props.Visible)
			then self.props.Visible:map(function(value)
				return value and hasMicPermissions or shouldShowCameraIndicator
			end)
			else hasMicPermissions or shouldShowCameraIndicator,
	}, {
		Scale = Roact.createElement("UIScale", {
			Scale = if not self.props.isInsideMaximizeDistance then 0.75 else 1,
		}),
		UICorner = Roact.createElement("UICorner", {
			CornerRadius = UDim.new(0, iconCornerRadiusOffset),
		}),
		Container = Roact.createElement(
			"ImageLabel",
			Dictionary.join({
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, chatSettings.ImageLabel),
			{
				UICorner = Roact.createElement("UICorner", {
					CornerRadius = UDim.new(0, iconCornerRadiusOffset),
				}),
				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				MicrophoneBubble = hasMicPermissions and Roact.createElement(ControlBubble, {
					LayoutOrder = 1,
					onActivated = self.toggleMic,
					chatSettings = chatSettings,
					controlBubbleSize = iconButtonSize,
					cornerRadiusOffset = iconCornerRadiusOffset,
					iconAssetName = shouldShowMicOffIndicator and "icons/controls/voice/microphone_off_light" or nil,
					iconSize = AvatarChatUISettings.IconSize,
					iconTransparency = AvatarChatUISettings.IconTransparency,
					voiceState = if GetFFlagExpChatUseVoiceParticipantsStore() then nil else self.props.voiceState,
					iconStyle = iconStyle,
					isUserToxic = if GetFFlagExpChatUseVoiceParticipantsStore() then nil else self.props.isUserToxic,
					userId = if GetFFlagExpChatUseVoiceParticipantsStore() then self.props.userId else nil,
				}),
				Divider = hasMicPermissions and shouldShowCameraIndicator and Roact.createElement("Frame", {
					Size = AvatarChatUISettings.DividerSize,
					AnchorPoint = Vector2.new(0.5, 1),
					BorderSizePixel = 0,
					LayoutOrder = 2,
					ZIndex = 1,
					BackgroundColor3 = AvatarChatUISettings.DividerColor,
				}),
				CameraBubble = shouldShowCameraIndicator and Roact.createElement(ControlBubble, {
					LayoutOrder = 3,
					onActivated = self.onVideoButtonPressed or self.toggleVideo,
					chatSettings = chatSettings,
					cornerRadiusOffset = iconCornerRadiusOffset,
					controlBubbleSize = iconButtonSize,
					iconAssetName = iconAssetName,
					iconSize = AvatarChatUISettings.IconSize,
					iconTransparency = AvatarChatUISettings.IconTransparency,
					iconStyle = iconStyle,
					isUserToxic = if GetFFlagExpChatUseVoiceParticipantsStore() then nil else self.props.isUserToxic,
				}),
			}
		),
		Carat = chatSettings.TailVisible and Roact.createElement("ImageLabel", {
			LayoutOrder = 3,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -1),
			Size = UDim2.fromOffset(12, 8),
			Image = "rbxasset://textures/ui/InGameChat/Caret.png",
			ImageColor3 = chatSettings.BackgroundColor3,
			ImageTransparency = chatSettings.BackgroundTransparency,
		}, {
			CaratGradient = chatSettings.UIGradient and Roact.createElement("UIGradient", chatSettings.UIGradient),
		}),
		BubbleGradient = chatSettings.UIGradient and Roact.createElement("UIGradient", chatSettings.UIGradient),
		VideoEnabledChanged = FaceAnimatorService and Roact.createElement(EventConnection, {
			event = FaceAnimatorService:GetPropertyChangedSignal("VideoAnimationEnabled"),
			callback = self.updateVideo,
		}) or nil,
	})
end

local function mapStateToProps(props, p)
	local isUserToxic = false
	if GetFFlagExpChatEnableVoiceReverseNudge() and props.ReverseNudgeToxicUsers then
		isUserToxic = props.ReverseNudgeToxicUsers[p.userId]
		if isUserToxic == nil then
			isUserToxic = false
		end
	end

	return {
		voiceState = props.Voice.participants[p.userId],
		isUserToxic = isUserToxic,
	}
end

if GetFFlagExpChatUseVoiceParticipantsStore() then
	return PlayerButtons
end
return RoactRodux.connect(mapStateToProps)(PlayerButtons)