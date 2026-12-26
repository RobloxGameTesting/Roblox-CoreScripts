local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local Foundation = require(parent2.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local FadeController = require(parent.FadeController)
local AdLabel = require(parent.AdLabel)
local CircularButton = require(parent.CircularButton)
local LivePreviewWatermark = require(parent.LivePreviewWatermark)

local Flags = require(script.Parent.Flags)
local SharedFlags = require(parent2.SharedFlags)
local UIBlox = require(parent2.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local Images = UIBlox.App.ImageSet.Images
local iconscontrolsspeakerMute = Images["icons/controls/speakerMute"]
local iconscontrolsspeaker = Images["icons/controls/speaker"]
local iconsactionspreviewExpand = Images["icons/actions/previewExpand"]
local iconsactionspreviewShrink = Images["icons/actions/previewShrink"]
local iconscontrolsmediaplaylarge = Images["icons/controls/media-play-large"]
local iconscontrolsmediapauselarge = Images["icons/controls/media-pause-large"]
local iconsnavigationclose = Images["icons/navigation/close"]
local component_assetscircle_42_stroke_3 = Images["component_assets/circle_42_stroke_3"]

local fFlagEnableReportAdDropdown = Flags.GetFFlagEnableReportAdDropdown()
local enableHideReportAdModalDuringScreenshot = Flags.GetEnableHideReportAdModalDuringScreenshot()
local FFlagFixReportAdInfoDuringRotation = Flags.FFlagFixReportAdInfoDuringRotation
local FFlagInExperienceUseAppStyleProvider = SharedFlags.FFlagInExperienceUseAppStyleProvider
local ArgCheck
if FFlagFixReportAdInfoDuringRotation then
	ArgCheck = require(parent2.ArgCheck)
end

local ReportAdPopup = if fFlagEnableReportAdDropdown then require(parent.ReportAdPopup) else nil
local AdDropdownMenu = if fFlagEnableReportAdDropdown then require(parent.AdDropdownMenu) else nil

local AdsInteractivityTelemetry = require(parent.AdsInteractivityTelemetry)

local AdsInteractivityControls = Roact.PureComponent:extend("AdsInteractivityControls")

local function opacityToTransparency(x) -- 7 equivalent calls inferred from this helper
	return 1 - x
end

local adGuiInteractivityPixelsPerStud = Flags.GetAdGuiInteractivityPixelsPerStud()

local function getAdornee(adGui) -- 2 equivalent calls inferred from this helper
	if adGui == nil then
		return nil
	end
	if adGui.Adornee ~= nil then
		return adGui.Adornee
	elseif adGui.Parent ~= nil and adGui.Parent:IsA("BasePart") then
		return adGui.Parent
	end

	return nil
end

function AdsInteractivityControls:init()
	if game:GetEngineFeature("DeprecateCpv15") then
		self.state = {
			adUIType = Enum.AdUIType.None,
			adGuiRectStuds = Vector2.new(0, 0),
			isViewable = false,
			videoPlaying = false,
			isFullscreen = false,
			eudsaPromptActive = false,
			isDropDownOpen = false,
			isReportAdPopupOpen = false,
			hideLivePreviewWatermark = false,
		}
	else
		self.state = {
			adUIType = Enum.AdUIType.None,
			adGuiRectStuds = Vector2.new(0, 0),
			isViewable = false,
			videoPlaying = false,
			isFullscreen = false,
			isClickToPlay = false,
			eudsaPromptActive = false,
			isDropDownOpen = false,
			isReportAdPopupOpen = false,
			hideLivePreviewWatermark = false,
		}
	end

	local function onAdorneeChanged()
		self:setState({ adornee = getAdornee(self.props.adGui) }) -- inferred equivalent call
	end

	self.signalConnections = {
		self.props.adGui:GetPropertyChangedSignal("Adornee"):Connect(onAdorneeChanged),
		self.props.adGui:GetPropertyChangedSignal("Parent"):Connect(onAdorneeChanged),
	}

	self.props.adGui.adGuiStateChanged:Connect(function(state)
		self:setState(state)
	end)

	self.fadeController = FadeController.new()
	self.controlsOpacity, self.updateControlsOpacity = Roact.createBinding(1)

	self.fadeController:subscribe(function(p)
		self.updateControlsOpacity(p)
	end)

	self.props.adGui:forwardStateToLuaUI()
end

function AdsInteractivityControls:willUnmount()
	for _, signalConnection in ipairs(self.signalConnections) do
		signalConnection:Disconnect()
	end
end

function AdsInteractivityControls:render()
	if not self.props.adGui then
		return nil
	end

	local isVideo = self.state.adUIType == Enum.AdUIType.Video
	local isNone = self.state.adUIType == Enum.AdUIType.None

	local image
	if game:GetEngineFeature("DeprecateCpv15") then
		if isVideo and self.state.isFullscreen then
			if self.state.videoPlaying then
				image = iconscontrolsmediapauselarge
			else
				image = iconscontrolsmediaplaylarge
			end
		end
	elseif isVideo then
		if
			self.state.isFullscreen and not self.state.videoPlaying
			or self.state.isClickToPlay and not self.state.isFullscreen
		then
			image = iconscontrolsmediaplaylarge
		elseif self.state.isFullscreen and self.state.videoPlaying then
			image = iconscontrolsmediapauselarge
		end
	end

	local isFullscreen = isVideo and self.state.isFullscreen

	local videoPlaying
	if game:GetEngineFeature("DeprecateCpv15") then
		videoPlaying = isVideo and not self.state.isFullscreen and self.state.videoPlaying
	else
		videoPlaying = isVideo
			and not self.state.isFullscreen
			and not self.state.isClickToPlay
			and self.state.videoPlaying
	end

	local image2 = self.state.volumeEnabled and iconscontrolsspeaker or iconscontrolsspeakerMute
	local image3 = self.state.isFullscreen and iconsactionspreviewShrink or iconsactionspreviewExpand
	local vector2 = Vector2.new(0.10038949275, 0.17847020934)
	if not self.state.isFullscreen then
		vector2 *= 1.5
	end
	local visible = self.controlsOpacity:map(function(value: number): boolean
		if image == iconscontrolsmediaplaylarge then
			return true
		end
		return image ~= nil and value and value > 0
	end)

	if not self.state.isViewable then
		visible = false
	end

	local mapped = self.controlsOpacity:map(function(value: number)
		if image == iconscontrolsmediaplaylarge then
			return opacityToTransparency(0.8) -- inferred equivalent call
		end
		return opacityToTransparency(value * 0.8) -- inferred equivalent call
	end)

	return Roact.createElement("SurfaceGui", {
		ZOffset = 1,
		ZIndexBehavior = if fFlagEnableReportAdDropdown then Enum.ZIndexBehavior.Sibling else Enum.ZIndexBehavior.Global,
		LightInfluence = 0,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = adGuiInteractivityPixelsPerStud,
		Adornee = getAdornee(self.props.adGui), -- inferred equivalent call
		Face = self.props.adGui.Face,
		AlwaysOnTop = self.state.isFullscreen,
		Brightness = 2,
	}, {
		InteractiveArea = Roact.createElement("TextButton", {
			Size = UDim2.fromOffset(
				self.state.adGuiRectStuds.X * adGuiInteractivityPixelsPerStud,
				self.state.adGuiRectStuds.Y * adGuiInteractivityPixelsPerStud
			),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = self.controlsOpacity:map(function(value: number)
				if image == iconscontrolsmediaplaylarge then
					return opacityToTransparency(0.3) -- inferred equivalent call
				end
				return opacityToTransparency(value * 0.3) -- inferred equivalent call
			end),

			Text = "",
			[Roact.Event.MouseMoved] = function(_, _)
				if isVideo and self.state.isFullscreen then
					self.fadeController:updateLastInputTime()
				end
			end,
			[Roact.Event.Activated] = function(_, input)
				if fFlagEnableReportAdDropdown and self.state.isDropDownOpen then
					self:setState({ isDropDownOpen = false })
					self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayEventTriggered)

					self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayButtonClicked)
					local logAdMenuEvent = AdsInteractivityTelemetry.logAdMenuEvent
					logAdMenuEvent("close")
					return
				end
				if isVideo then
					if not self.state.isFullscreen then
						if self.state.isViewable then
							self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.FullscreenButtonClicked)
						end
					elseif self.state.videoPlaying then
						if input.UserInputType == Enum.UserInputType.Touch then
							if self.fadeController:inProgress() and not self.fadeController:isFading() then
								self.fadeController:skipToFade()
							else
								self.fadeController:updateLastInputTime()
							end
						else
							self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PauseButtonClicked)
						end
					else
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayButtonClicked)
					end
				end
			end,
		}, {
			AbuseReportingModal = fFlagEnableReportAdDropdown
				and ReportAdPopup
				and self.state.isReportAdPopupOpen
				and Roact.createElement(ReportAdPopup, {
					showReportAdPopup = self.state.isReportAdPopupOpen,
					onClose = function()
						self:setState({ isReportAdPopupOpen = false })
					end,
					onOpen = if enableHideReportAdModalDuringScreenshot
						then function()
							self:setState({ isReportAdPopupOpen = true })
							local logReportAdEvent = AdsInteractivityTelemetry.logReportAdEvent
							logReportAdEvent("open")
						end
						else nil,

					adInfo = if FFlagFixReportAdInfoDuringRotation
						then ArgCheck.isNotNil(self.state.reportAdInfo, "reportAdInfo") or self.props.adGui:GetSingleReportAdInfo()
						else self.props.adGui:GetSingleReportAdInfo(),
				})
				or nil,

			AdDropdownMenu = if fFlagEnableReportAdDropdown and AdDropdownMenu
				then Roact.createElement(AdDropdownMenu, {
					showDropDownMenu = self.state.isDropDownOpen,
					onWhyThisAdActivated = function()
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.WhyThisAdClicked)
						local logWhyThisAdEvent = AdsInteractivityTelemetry.logWhyThisAdEvent
						logWhyThisAdEvent()
					end,
					onReportAdActivated = function()
						self:setState({ isReportAdPopupOpen = true })
					end,
					transparency = opacityToTransparency(0.8), -- inferred equivalent call
				})
				else nil,

			AdLabel = Roact.createElement(AdLabel, {
				onActivated = if fFlagEnableReportAdDropdown
					then function()
						if FFlagFixReportAdInfoDuringRotation then
							local state = {
								isDropDownOpen = not self.state.isDropDownOpen,
							}
							if not self.state.isDropDownOpen then
								state.reportAdInfo = self.props.adGui:GetSingleReportAdInfo()
							end
							self:setState(state)
						else
							self:setState({
								isDropDownOpen = not self.state.isDropDownOpen,
							})
						end
						if self.state.isDropDownOpen then
							self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayEventTriggered)
							self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayButtonClicked)
						else
							self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PauseEventTriggered)
							self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PauseButtonClicked)
						end
						local logAdMenuEvent = AdsInteractivityTelemetry.logAdMenuEvent
						logAdMenuEvent(self.state.isDropDownOpen and "open" or "close")
					end
					else function()
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.AdLabelClicked)
					end,
				isMenuOpen = self.state.isDropDownOpen,
				Visible = not isNone,
			}),
			CloseButton = Roact.createElement(CircularButton, {
				HorizontalScale = 0.06884057971,
				Position = UDim2.fromScale(0.995, 0.005),
				AnchorPoint = Vector2.new(1, 0),
				ImageSize = UDim2.fromScale(0.8, 0.8),
				Image = iconsnavigationclose,
				Visible = isFullscreen,
				Transparency = mapped,
				AutoButtonColor = not fFlagEnableReportAdDropdown or not self.state.isDropDownOpen,
				onActivated = function()
					if fFlagEnableReportAdDropdown and self.state.isDropDownOpen then
						self:setState({ isDropDownOpen = false })
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayEventTriggered)
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayButtonClicked)
						local logAdMenuEvent = AdsInteractivityTelemetry.logAdMenuEvent
						logAdMenuEvent("close")
						return
					end
					self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.CloseButtonClicked)
				end,
			}),
			PlayPauseButton = Roact.createElement("ImageButton", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(vector2.X, vector2.Y),
				Visible = visible,
				AutoButtonColor = not fFlagEnableReportAdDropdown or not self.state.isDropDownOpen,
				[Roact.Event.Activated] = function()
					if fFlagEnableReportAdDropdown and self.state.isDropDownOpen then
						self:setState({ isDropDownOpen = false })
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayEventTriggered)
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayButtonClicked)
						local logAdMenuEvent = AdsInteractivityTelemetry.logAdMenuEvent
						logAdMenuEvent("close")
						return
					end
					if image == iconscontrolsmediaplaylarge then
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayButtonClicked)
					elseif image == iconscontrolsmediapauselarge then
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PauseButtonClicked)
					end
				end,
			}, {
				circle = Roact.createElement(ImageSetLabel, {
					Image = component_assetscircle_42_stroke_3,
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ImageTransparency = mapped,
				}),
				icon = Roact.createElement(ImageSetLabel, {
					Image = image,
					Size = UDim2.fromScale(0.6, 0.6),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ImageTransparency = mapped,
				}),
			}),
			VolumeButton = Roact.createElement(CircularButton, {
				Visible = videoPlaying,
				Position = UDim2.fromScale(0.075, 0.75),
				HorizontalScale = 0.12,
				Image = image2,
				ImageSize = UDim2.fromScale(0.8, 0.8),
				AutoButtonColor = not fFlagEnableReportAdDropdown or not self.state.isDropDownOpen,
				onActivated = function()
					if fFlagEnableReportAdDropdown and self.state.isDropDownOpen then
						self:setState({ isDropDownOpen = false })
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayEventTriggered)
						local logAdMenuEvent = AdsInteractivityTelemetry.logAdMenuEvent
						logAdMenuEvent("close")
						return
					end
					self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.VolumeButtonClicked)
				end,
				Transparency = opacityToTransparency(0.8), -- inferred equivalent call
			}),
			FullscreenButton = Roact.createElement(CircularButton, {
				Visible = videoPlaying,
				Position = UDim2.fromScale(0.87625, 0.75),
				AnchorPoint = Vector2.new(1, 0),
				HorizontalScale = 0.12,
				Image = image3,
				ImageSize = UDim2.fromScale(0.7, 0.7),
				AutoButtonColor = not fFlagEnableReportAdDropdown or not self.state.isDropDownOpen,
				onActivated = function()
					if fFlagEnableReportAdDropdown and self.state.isDropDownOpen then
						self:setState({ isDropDownOpen = false })
						self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.PlayEventTriggered)
						local logAdMenuEvent = AdsInteractivityTelemetry.logAdMenuEvent
						logAdMenuEvent("close")
						return
					end
					self.props.adGui:HandleLuaUIEvent(Enum.AdUIEventType.FullscreenButtonClicked)
				end,
				Transparency = opacityToTransparency(0.8), -- inferred equivalent call
			}),
			LivePreviewWatermark = Roact.createElement(
				LivePreviewWatermark,
				{ IsVisible = not self.state.hideLivePreviewWatermark } or nil
			) or nil,
		}),
	})
end

local function AdsInteractivityFunctionalWrapper(props)
	return Roact.createElement(AppStyleProvider, {
		style = { themeName = ColorMode.Dark },
	}, {
		AdsInteractivityControls = Roact.createElement(AdsInteractivityControls, props),
	})
end
if FFlagInExperienceUseAppStyleProvider then
	return AdsInteractivityFunctionalWrapper
end

return AdsInteractivityControls