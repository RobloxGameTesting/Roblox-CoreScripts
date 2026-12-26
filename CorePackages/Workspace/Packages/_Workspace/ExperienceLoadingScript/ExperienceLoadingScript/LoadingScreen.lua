local ExperienceLoadingScript = script:FindFirstAncestor("ExperienceLoadingScript")

local FFlagUseSharedLoadingScreenView = require(ExperienceLoadingScript.Flags.FFlagUseSharedLoadingScreenView)
if FFlagUseSharedLoadingScreenView then
	return require(ExperienceLoadingScript.LoadingScreenWrapper)
end

local parent = ExperienceLoadingScript.Parent

local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local ExperienceService = game:GetService("ExperienceService")
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local ExternalEventConnection = require(parent.RoactUtils).ExternalEventConnection
local GetGameProductInfo = require(ExperienceLoadingScript.Thunks.GetGameProductInfo)
local GetIsSubjectToChinaPolicies = require(ExperienceLoadingScript.Thunks.GetIsSubjectToChinaPolicies)
local GetUniverseId = require(ExperienceLoadingScript.Thunks.GetUniverseId)
local ProgressLoading = require(parent.ProgressLoading)
local PlaceLauncherState = ProgressLoading.PlaceLauncherState

local VerifiedBadges = require(parent.VerifiedBadges)
local LoggingProtocol = require(parent.LoggingProtocol)
local UIBlox = require(parent.UIBlox)
local FFlagLoadingScreenControlMilestones = require(parent.SharedFlags).FFlagLoadingScreenControlMilestones
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge
local LoadingScreenMilestones = require(parent.ProgressLoading.LoadingScreenMilestones)

local withStyle = UIBlox.Style.withStyle
local Responsive = require(parent.Responsive)

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local FoundationProvider = Foundation.FoundationProvider
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local AutoTranslateBadge = ProgressLoading.AutoTranslateBadge
local LoadingScreenTelemetry = require(parent.ProgressLoading.LoadingScreenTelemetry)
local PolicyContainer = ProgressLoading.PolicyContainer
local ServerStatus = ProgressLoading.ServerStatus
local ServerStatusWithCountdown = ProgressLoading.ServerStatusWithCountdown
local RatingBadgeSlot = require(parent.ProgressLoading.RatingBadgeSlot)
local Constants = require(parent.ProgressLoading.Constants)
local Signals = require(parent.Signals)

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local QueueExperimentation = require(parent.SocialExperiments).QueueExperimentation

local GetFFlagReportFirstExperienceCancelled = require(ExperienceLoadingScript.Flags.GetFFlagReportFirstExperienceCancelled)

local Game = require(parent.MockableProxyServices).game

local createNetworking = ProgressLoading.createNetworking

local LOADING_SCREEN_DISPLAY_ORDER = Constants.LOADING_SCREEN_DISPLAY_ORDER

local vector2 = Vector2.new(768, 432)

local color = Color3.fromRGB(101, 102, 104)

local config = {
	MOBILE_PORTRAIT = { TOP = 44, BOTTOM = 44, LEFT = 24, RIGHT = 24 },
	MOBILE_LANDSCAPE = { TOP = 24, BOTTOM = 24, LEFT = 44, RIGHT = 44 },
	DESKTOP = { TOP = 24, BOTTOM = 24, LEFT = 24, RIGHT = 24 },
	CONSOLE = { TOP = 64, BOTTOM = 64, LEFT = 64, RIGHT = 64 },
}

local tenFootInterface = require(parent.AppCommonLib).isTenFootInterface()
local platform = UserInputService:GetPlatform()
local isIOS = platform == Enum.Platform.IOS or platform == Enum.Platform.Android

local list = { 150, 256 }

local inputBeganConnection
local v = 0
local lastTime = math.huge

local function getPadding(isPortrait) -- 1 equivalent call inferred from this helper
	if isIOS then
		return isPortrait and config.MOBILE_PORTRAIT or config.MOBILE_LANDSCAPE
	elseif tenFootInterface then
		return config.CONSOLE
	end
	return config.DESKTOP
end

local function lerp(list, value: number) -- 35 equivalent calls inferred from this helper
	if type(list) == "table" and #list >= 2 then
		local clamped = math.clamp(value, 0, 1)
		return list[1] * (1 - clamped) + list[2] * clamped
	end
	return 0
end

local functions = {
	FadeIn = function(p: number, _, data, callback)
		local list = { 1, 1 }
		local list2 = { 1, 0 }
		local list3 = { 1, 0.2 }
		if p <= 0.6 then
			local value = p / 0.6
			data.iconTransparency(lerp(list2, value)) -- inferred equivalent call
			data.iconSize(lerp(list, value)) -- inferred equivalent call
			data.infoFrameTransparency(lerp(list3, value)) -- inferred equivalent call
			data.thumbnailTransparency(lerp(list2, value)) -- inferred equivalent call
			data.placeTextTransparency(lerp(list2, value)) -- inferred equivalent call
			data.placeTextSize(lerp(list, value)) -- inferred equivalent call
			data.creatorTextTransparency(lerp(list2, value)) -- inferred equivalent call
			data.creatorTextSize(lerp(list, value)) -- inferred equivalent call
		else
			data.iconTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.iconSize(lerp(list, 1)) -- inferred equivalent call
			data.infoFrameTransparency(lerp(list3, 1)) -- inferred equivalent call
			data.thumbnailTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.placeTextTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.placeTextSize(lerp(list, 1)) -- inferred equivalent call
			data.creatorTextTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.creatorTextSize(lerp(list, 1)) -- inferred equivalent call
			callback()
		end
	end,
	FadeOut = function(p: number, _, data, callback)
		local list = { 1, 0.6 }
		local list2 = { 0, 1 }
		local list3 = { 0.2, 1 }

		if p <= 0.6 then
			local value = p / 0.6
			data.iconTransparency(lerp(list2, value)) -- inferred equivalent call
			data.iconSize(lerp(list, value)) -- inferred equivalent call
			data.infoFrameTransparency(lerp(list3, value)) -- inferred equivalent call
			data.thumbnailTransparency(lerp(list2, value)) -- inferred equivalent call
			data.placeTextTransparency(lerp(list2, value)) -- inferred equivalent call
			data.placeTextSize(lerp(list, value)) -- inferred equivalent call
			data.creatorTextTransparency(lerp(list2, value)) -- inferred equivalent call
			data.creatorTextSize(lerp(list, value)) -- inferred equivalent call
		else
			RunService:SetRobloxGuiFocused(false)

			data.iconTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.iconSize(lerp(list, 1)) -- inferred equivalent call
			data.infoFrameTransparency(lerp(list3, 1)) -- inferred equivalent call
			data.thumbnailTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.placeTextTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.placeTextSize(lerp(list, 1)) -- inferred equivalent call
			data.creatorTextTransparency(lerp(list2, 1)) -- inferred equivalent call
			data.creatorTextSize(lerp(list, 1)) -- inferred equivalent call
			callback()
		end
	end,
}

local function disconnectAndCloseHealthStat() -- 1 equivalent call inferred from this helper
	if inputBeganConnection then
		inputBeganConnection:disconnect()
		inputBeganConnection = nil
		GuiService:CloseStatsBasedOnInputString("ConnectionHealth")
	end
end

local LoadingScreen = Roact.Component:extend("LoadingScreen")

function LoadingScreen:playAnimation(animationFunction, transitionTime, callback)
	self.animationStartTime = tick()
	self.animationFunction = animationFunction

	if not self.renderSteppedConnection then
		self.renderSteppedConnection = RunService.RenderStepped:Connect(function()
			self.animationFunction(tick() - self.animationStartTime, transitionTime, self.updateBindings, function()
				self:stopAnimation()
				if callback then
					callback()
				end
			end)
		end)
	end
end

function LoadingScreen:stopAnimation()
	if self.renderSteppedConnection then
		self.renderSteppedConnection:Disconnect()
		self.renderSteppedConnection = nil
	end
end

function LoadingScreen:renderBackground(p)
	local thumbnailScaledWidth = self.state.thumbnailScaledWidth
	local thumbnailScaledHeight = self.state.thumbnailScaledHeight
	local thumbnailPositionX = self.state.thumbnailPositionX
	local image = ""
	if self.props.placeId and self.props.placeId > 0 then
		image = ("rbxthumb://type=GameThumbnail&id=%d&w=768&h=432"):format(self.props.placeId)
	end

	local reducedMotion = p.Settings.ReducedMotion
	return Roact.createElement("ScreenGui", {
		DisplayOrder = LOADING_SCREEN_DISPLAY_ORDER,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Roact.createElement("Frame", {
			Name = "BackgroundFrame",
			[Roact.Change.AbsoluteSize] = self.onAbsoluteSizeChange,
			BackgroundColor3 = p.Theme.BackgroundUIDefault.Color,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Active = true,
		}, {
			ThumbnailImage = Roact.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = image,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(thumbnailPositionX, 0.5),
				Size = UDim2.fromOffset(thumbnailScaledWidth, thumbnailScaledHeight),
				ImageTransparency = self.bindings.thumbnailTransparency,
			}),
			renderStepped = not reducedMotion and Roact.createElement(ExternalEventConnection, {
				event = RunService.RenderStepped,
				callback = self.renderBackgroundSteppedCallback,
			}),
		}),
	})
end

function LoadingScreen:showConnnectionHealthDebugMenu(_)
	if v == 0 then
		v = 1
		lastTime = tick()
		return
	end
	if isIOS and tick() - lastTime <= 0.5 then
		GuiService:ShowStatsBasedOnInputString("ConnectionHealth")
	end

	v = 0
	lastTime = math.huge
end

function LoadingScreen:renderPlaceIcon(p)
	local shimPos = self.state.shimPos
	local value = self.bindings.iconTransparency:getValue()
	local image = ""
	if self.props.universeId and self.props.universeId > 0 then
		image = ("rbxthumb://type=GameIcon&id=%d&w=256&h=256"):format(self.props.universeId)
	end

	local reducedMotion = p.Settings.ReducedMotion
	return Roact.createElement("Frame", {
		Name = "IconFrame",
		BackgroundTransparency = self.bindings.iconTransparency,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Size = self.bindings.iconSize,
		Position = UDim2.fromScale(0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Active = true,
	}, {
		LoadingOverlay = not reducedMotion and Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			ZIndex = 2,
		}, {
			Corner = Roact.createElement("UICorner"),
			Gradient = Roact.createElement("UIGradient", {
				Rotation = 25,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0.5, 0.5, 0.5)),
					ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.new(0.5, 0.5, 0.5)),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, lerp({ 0.7, 1 }, value)), -- inferred equivalent call
					NumberSequenceKeypoint.new(0.5, lerp({ 0.3, 1 }, value)), -- inferred equivalent call
					NumberSequenceKeypoint.new(1, lerp({ 0.7, 1 }, value)), -- inferred equivalent call
				}),
				Offset = Vector2.new(shimPos, 0),
			}),
			renderStepped = Roact.createElement(ExternalEventConnection, {
				event = RunService.RenderStepped,
				callback = self.renderShimmerCallback,
			}),
		}),
		GameIconImage = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = image,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ImageTransparency = self.bindings.iconTransparency,
		}, {
			Corner = Roact.createElement("UICorner"),
		}),
		Corner = Roact.createElement("UICorner"),
	})
end

function LoadingScreen:renderInfoFrame(p)
	local productInfo = self.props.productInfo
	local name = productInfo and productInfo.Name or ""
	local name2 = productInfo and productInfo.Creator.Name or ""

	if productInfo and productInfo.Creator.HasVerifiedBadge then
		name2 = VerifiedBadges.appendVerifiedBadge(name2)
	end

	local v = math.max(self.state.absoluteSize.X, self.state.absoluteSize.Y) / 1024
	local clamped = math.clamp(v * list[1], list[1], list[2])
	return Roact.createElement("Frame", {
		Name = "InfoFrame",
		BackgroundColor3 = p.Theme.BackgroundMuted.Color,
		BackgroundTransparency = self.bindings.infoFrameTransparency,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = self.isPortrait and UDim2.fromScale(1, 0) or UDim2.fromScale(0.6, 0),
		Active = true,
		[Roact.Change.AbsoluteSize] = function(guiObject)
			self.updateBindings.updateInfoFrameAbsoluteSize(guiObject.AbsoluteSize)
		end,
	}, {
		PlaceIcon = self:renderPlaceIcon(p),
		TextLayoutFrame = Roact.createElement("Frame", {
			Name = "TextLayout",
			BackgroundColor3 = p.Theme.BackgroundMuted.Color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new(0.5, 0, 0, clamped / 2),
			Size = UDim2.fromScale(1, 0),
			Active = true,
		}, {
			PlaceLabel = Roact.createElement("TextLabel", {
				Name = "PlaceLabel",
				BackgroundTransparency = 1,
				TextTransparency = self.bindings.placeTextTransparency,
				Size = UDim2.fromScale(0.8, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				FontFace = normalizeFontFace(p.Tokens.Typography.HeadingLarge.Font),
				TextSize = self.bindings.placeTextSize,
				TextScaled = false,
				TextWrapped = true,
				TextColor3 = p.Theme.TextEmphasis.Color,
				TextStrokeTransparency = 1,
				Text = name,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 2,
				LayoutOrder = 1,
				TextTruncate = Enum.TextTruncate.AtEnd,
				RichText = false,
			}),
			CreatorLabel = Roact.createElement("TextLabel", {
				Name = "CreatorLabel",
				BackgroundTransparency = 1,
				TextTransparency = self.bindings.creatorTextTransparency,
				Size = UDim2.fromScale(0.6, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				AutomaticSize = Enum.AutomaticSize.Y,
				FontFace = normalizeFontFace(p.Tokens.Typography.BodySmall.Font),
				TextSize = self.bindings.creatorTextSize,
				TextWrapped = true,
				TextScaled = false,
				TextColor3 = p.Theme.TextDefault.Color,
				TextStrokeTransparency = 1,
				Text = name2,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 2,
				LayoutOrder = 2,
				TextTruncate = Enum.TextTruncate.AtEnd,
				RichText = false,
			}),
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, if isIOS then 12 else 36),
			}),
			Padding = Roact.createElement("UIPadding", {
				PaddingTop = UDim.new(0, if isIOS then 12 else 36),
				PaddingBottom = UDim.new(0, if isIOS then 12 else 36),
			}),
		}),
		Corner = Roact.createElement("UICorner"),
	})
end

function LoadingScreen:renderMain(p)
	local padding = getPadding(self.isPortrait) -- inferred equivalent call

	local reducedMotion = p.Settings.ReducedMotion
	return Roact.createElement("ScreenGui", {
		DisplayOrder = LOADING_SCREEN_DISPLAY_ORDER + 1,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		OnTopOfCoreBlur = true,
	}, {
		DarkGradient = Roact.createElement("Frame", {
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}, {
			Gradient = Roact.createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
					ColorSequenceKeypoint.new(0.5, Color3.new(0, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(1, 0.5),
				}),
			}),
			Spinner = reducedMotion and Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				ZIndex = 20,
			}, {
				Roact.createElement(Loading, {
					size = IconSize.Medium,
					Position = UDim2.new(1, 0, 1, 0),
					AnchorPoint = Vector2.new(1, 1),
				}),
			}),
			infoFrame = self:renderInfoFrame(p),
			AutoTranslate = self:renderAutoTranslate(),
			serverFrame = if not self.isQueueTreatmentEnabled then self:renderServerFrame(p) else nil,
			policyContainer =
				if self.isQueueTreatmentEnabled or self:isPolicyTextAtTop() then self:renderPolicyContainer() else nil,

			serverStatusContainer = if self.isQueueTreatmentEnabled and not FFlagLoadingScreenRatingBadge
				then self:renderServerStatus()
				else nil,

			queueStack =
				if FFlagLoadingScreenRatingBadge and self.isQueueTreatmentEnabled then self:renderQueueStack() else nil,

			closeBtn = self:renderCloseBtn(p),
			gamepadCancelBtn = self:renderGamepadCancelBtn(p),
			Padding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, padding.LEFT),
				PaddingRight = UDim.new(0, padding.RIGHT),
				PaddingTop = UDim.new(0, padding.TOP),
				PaddingBottom = UDim.new(0, padding.BOTTOM),
			}),
		}),
	})
end

function LoadingScreen:renderCloseBtn(_)
	if
		self.props.preferredInputRef.current ~= Responsive.Input.Directional
		and not self.state.showCloseBtn
		and tick() - self.startTime > 5
	then
		self:setState({ showCloseBtn = true })
	end

	return self.state.showCloseBtn and Roact.createElement("ImageButton", {
		Name = "CloseButton",
		Image = "rbxasset://textures/loading/cancelButton.png",
		ImageTransparency = 0,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(
			if self.isQueueTreatmentEnabled then 32 else 32,
			if self.isQueueTreatmentEnabled then 32 else 32
		),
		Active = false,
		ZIndex = 10,
		[Roact.Event.MouseButton1Click] = function()
			if FFlagLoadingScreenControlMilestones and self.props.milestones then
				self.props.milestones.abort(LoadingScreenMilestones.AbortReason.Cancelled)
			end
			if FFlagLoadingScreenRatingBadge and self.props.ratingDisplay then
				self.props.ratingDisplay.controller.abort()
			end
			if GetFFlagReportFirstExperienceCancelled then
				LoggingProtocol.default:logEventOnce("first_experience_cancelled")
			end
			game:Shutdown()
		end,
	})
end

function LoadingScreen:renderServerFrame(player)
	local serverStatusText = self.state.serverStatusText
	local isSubjectToChinaPolicies = self.props.isSubjectToChinaPolicies
	local textSize = if tenFootInterface then 16 else 12
	local textSize2 = if tenFootInterface then 16 else 12
	return Roact.createElement("Frame", {
		Name = "ServerFrame",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, -48, 0.2, 0),
		Active = true,
	}, {
		Layout = if FFlagLoadingScreenRatingBadge
			then Roact.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})
			else nil,

		ratingBadge = if FFlagLoadingScreenRatingBadge then self:renderRatingBadge() else nil,
		PolicyLabel = isSubjectToChinaPolicies and not self:isPolicyTextAtTop() and Roact.createElement("TextLabel", {
			Name = "PolicyLabel",
			BackgroundTransparency = 1,
			Size = if FFlagLoadingScreenRatingBadge then UDim2.fromScale(1, 0) else UDim2.new(1, 0, 0, 2 * textSize2),
			AutomaticSize = if FFlagLoadingScreenRatingBadge then Enum.AutomaticSize.Y else nil,
			LayoutOrder = if FFlagLoadingScreenRatingBadge then 1 else nil,
			Position = UDim2.new(0, 0, 1, -4 * textSize - 2 * textSize2),
			FontFace = normalizeFontFace(player.Tokens.Typography.CaptionSmall.Font),
			TextSize = textSize2,
			TextWrapped = true,
			TextScaled = false,
			TextColor3 = player.Theme.TextDefault.Color,
			TextStrokeTransparency = 1,
			Text = localization:Format("Authentication.Login.WeChat.AntiAddictionText"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 2,
		}),
		JoinServerLabel = Roact.createElement("TextLabel", {
			Name = "JoinText",
			BackgroundTransparency = 1,
			Size = if FFlagLoadingScreenRatingBadge then UDim2.fromScale(1, 0) else UDim2.new(1, 0, 0, 4 * textSize),
			AutomaticSize = if FFlagLoadingScreenRatingBadge then Enum.AutomaticSize.Y else nil,
			LayoutOrder = if FFlagLoadingScreenRatingBadge then 3 else nil,
			Position = UDim2.new(0, 0, 1, -2 * textSize),
			FontFace = normalizeFontFace(player.Tokens.Typography.CaptionSmall.Font),
			TextSize = textSize,
			TextWrapped = true,
			TextScaled = false,
			TextColor3 = player.Theme.TextDefault.Color,
			TextStrokeTransparency = 1,
			Text = serverStatusText,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 2,
			RootLocalizationTable = CoreGui.CoreScriptLocalization,
			[Roact.Event.InputBegan] = not self.props.isSubjectToChinaPolicies and self.showConnnectionHealthDebugMenu
				or nil,
		}),
	})
end

function LoadingScreen:renderGamepadCancelBtn(p)
	return self.props.preferredInputRef.current == Responsive.Input.Directional
		and not self.state.gamepadCancelPressed
		and Roact.createElement("Frame", {
			Name = "GamepadCancelFrame",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromOffset(150, 48),
			Active = true,
		}, {
			CancelIcon = Roact.createElement("ImageLabel", {
				Name = "GamepadCancel",
				Image = "rbxasset://textures/ui/Controls/DesignSystem/ButtonB@2x.png",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(24, 24),
				Active = false,
				ZIndex = 10,
				LayoutOrder = 0,
			}),
			CancelLabel = Roact.createElement("TextLabel", {
				Name = "CancelText",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				FontFace = normalizeFontFace(p.Tokens.Typography.TitleLarge.Font),
				TextSize = 24,
				TextWrapped = true,
				TextColor3 = p.Theme.TextEmphasis.Color,
				TextStrokeTransparency = 1,
				Text = localization:Format("CoreScripts.TopBar.Back"),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 2,
				LayoutOrder = 1,
			}),
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 5),
			}),
		})
end

function LoadingScreen:init()
	self.thumbnailMoveSpd = 0.05
	self.fadeinComplete = false
	self.isPortrait = false
	self.startTime = tick()

	self.numberOfTaps = 0
	self.lastTapTime = math.huge

	self:setState({
		visible = true,
		absoluteSize = Vector2.new(0, 0),
		thumbnailPositionX = 0.5,
		thumbnailScaledWidth = vector2.x,
		thumbnailScaledHeight = vector2.y,
		shimPos = 0,
		serverStatusText = "",
		showCloseBtn = false,
		showTenFootCancelBtn = tenFootInterface,
		gamepadCancelPressed = false,
	})

	self.isQueueTreatmentEnabled = (
		QueueExperimentation.getIsJoinNewServerButtonEnabled()
		or QueueExperimentation.getIsAutoJoinNewServerEnabled()
	)
		and self.props.placeId > 0

	function self.onAbsoluteSizeChange(guiObject)
		self:setState({ absoluteSize = guiObject.AbsoluteSize })
		self.isPortrait = guiObject.AbsoluteSize.X < guiObject.AbsoluteSize.Y
		self.updateBindings.iconSize(1)
	end

	local function startFadeOut()
		self:stopAnimation()
		self:playAnimation(functions.FadeOut, {}, function()
			if FFlagLoadingScreenControlMilestones and self.props.milestones then
				self.props.milestones.record(LoadingScreenMilestones.Milestone.ScreenHidden)
			end
			self:setState({ visible = false })
		end)
	end

	Game.Loaded:Connect(function()
		local ratingDisplay = if FFlagLoadingScreenRatingBadge then self.props.ratingDisplay else nil
		if tenFootInterface and not ratingDisplay then
			ContextActionService:UnbindCoreAction("CancelGameLoad")
		end
		while not self.fadeinComplete do
			wait()
		end
		if ratingDisplay then
			ratingDisplay.requestDismiss(function()
				ContextActionService:UnbindCoreAction("CancelGameLoad")
				startFadeOut()
			end)
		else
			startFadeOut()
		end
	end)

	local binding, thumbnailTransparency = Roact.createBinding(1)
	local binding2, iconTransparency = Roact.createBinding(1)
	local binding3, iconSize = Roact.createBinding(0)
	local binding4, placeTextTransparency = Roact.createBinding(1)
	local binding5, placeTextSize = Roact.createBinding(0)
	local binding6, creatorTextTransparency = Roact.createBinding(1)
	local binding7, creatorTextSize = Roact.createBinding(0)
	local binding8, infoFrameTransparency = Roact.createBinding(1)
	local binding9, updateInfoFrameAbsoluteSize = Roact.createBinding(Vector2.new(0, 0))

	self.bindings = {
		thumbnailTransparency = binding,
		iconTransparency = binding2,
		iconSize = binding3:map(function(value): UDim2
			local v = math.max(self.state.absoluteSize.X, self.state.absoluteSize.Y) / 1024
			local clamped = math.clamp(v * list[1], list[1], list[2])
			return UDim2.fromOffset(clamped * value, clamped * value)
		end),
		placeTextTransparency = binding4,
		placeTextSize = binding5:map(function(value)
			return (isIOS and 20 or 36) * value
		end),
		creatorTextTransparency = binding6,
		creatorTextSize = binding7:map(function(value)
			return 20 * value
		end),
		infoFrameTransparency = binding8,
		infoFrameAbsoluteSize = binding9,
	}

	self.updateBindings = {
		thumbnailTransparency = thumbnailTransparency,
		iconTransparency = iconTransparency,
		iconSize = iconSize,
		placeTextTransparency = placeTextTransparency,
		placeTextSize = placeTextSize,
		creatorTextTransparency = creatorTextTransparency,
		creatorTextSize = creatorTextSize,
		infoFrameTransparency = infoFrameTransparency,
		updateInfoFrameAbsoluteSize = updateInfoFrameAbsoluteSize,
	}

	function self.renderBackgroundSteppedCallback(dt)
		local absoluteSize = self.state.absoluteSize
		local thumbnailScaledWidth = absoluteSize.x * 1.5
		local thumbnailScaledHeight = thumbnailScaledWidth / vector2.x * vector2.y

		if thumbnailScaledHeight < absoluteSize.y then
			thumbnailScaledWidth = absoluteSize.y / vector2.y * vector2.x
			thumbnailScaledHeight = absoluteSize.y
		end
		local v = thumbnailScaledWidth / absoluteSize.x / 2

		local max = math.max(v, 1 - v)

		local min = math.min(v, 1 - v)
		local thumbnailPositionX = self.state.thumbnailPositionX + self.thumbnailMoveSpd * dt
		if thumbnailPositionX >= max or thumbnailPositionX <= min then
			self.thumbnailMoveSpd = -self.thumbnailMoveSpd
			thumbnailPositionX = math.clamp(thumbnailPositionX, min, max)
		end

		self:setState({
			thumbnailPositionX = thumbnailPositionX,
			thumbnailScaledHeight = thumbnailScaledHeight,
			thumbnailScaledWidth = thumbnailScaledWidth,
		})
	end

	function self.renderShimmerCallback(dt)
		local shimPos = self.state.shimPos
		local shimPos2 = shimPos + dt * 1
		if shimPos2 > 1 then
			shimPos2 = -1
		end
		self:setState({ shimPos = shimPos2 })
	end

	if GuiService:GetUiMessage() ~= "" then
		self:setState({ serverStatusText = GuiService:GetUiMessage() })
	end

	GuiService.UiMessageChanged:Connect(function(uiMessageType, serverStatusText)
		if uiMessageType == Enum.UiMessageType.UiMessageInfo then
			self:setState({ serverStatusText = serverStatusText })
		end
	end)
	local flag = false
	ContextActionService:BindCoreAction(
		"CancelGameLoad",
		function(_, userInputState, _)
			if userInputState == Enum.UserInputState.Begin then
				flag = true
			elseif userInputState == Enum.UserInputState.End and flag then
				self:setState({ showTenFootCancelBtn = false })
				self:setState({ gamepadCancelPressed = true })

				ContextActionService:UnbindCoreAction("CancelGameLoad")

				if not game:IsLoaded() or FFlagLoadingScreenRatingBadge and self.props.ratingDisplay then
					if FFlagLoadingScreenControlMilestones and self.props.milestones then
						self.props.milestones.abort(LoadingScreenMilestones.AbortReason.Cancelled)
					end
					if FFlagLoadingScreenRatingBadge and self.props.ratingDisplay then
						self.props.ratingDisplay.controller.abort()
					end
					game:Shutdown()
				end
			end
		end,
		false,
		Enum.KeyCode.ButtonB
	)
end

function LoadingScreen:renderAutoTranslate()
	if self.props.universeId <= 0 then
		LoadingScreenTelemetry.countAutoTranslateZeroUniverseId()
		return nil
	end
	return Roact.createElement(AutoTranslateBadge, {
		universeId = self.props.universeId,
		positionBinding = self.bindings.infoFrameAbsoluteSize,
		transparencyBinding = self.bindings.infoFrameTransparency,
	})
end

function LoadingScreen:renderRatingBadge()
	if not self.props.ratingDisplay then
		return nil
	end
	return React.createElement(RatingBadgeSlot, {
		ratingDisplay = self.props.ratingDisplay,
		variant = "Card",
		LayoutOrder = 2,
	})
end

function LoadingScreen:renderQueueStack()
	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, {
		Layout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
		serverStatusContainer = self:renderServerStatus(),
		ratingBadge = self:renderRatingBadge(),
	})
end

function LoadingScreen:isPolicyTextAtTop()
	return FFlagLoadingScreenRatingBadge and self.state.ratingCompact == true
end

function LoadingScreen:renderPolicyContainer()
	if not self.props.isSubjectToChinaPolicies then
		return nil
	end
	return React.createElement(PolicyContainer, { position = UDim2.new(0, 0, 0, 32) })
end

function LoadingScreen:renderServerStatus()
	if QueueExperimentation.getIsAutoJoinNewServerEnabled() then
		return Roact.createElement(ServerStatusWithCountdown, {
			anchorPoint = Vector2.new(0.5, 1),
			isSubjectToChinaPolicies = self.props.isSubjectToChinaPolicies,
			placeId = self.props.placeId,
			position = UDim2.fromScale(0.5, 1),
			size = UDim2.fromScale(1, 0.2),
			universeId = self.props.universeId,
		})
	end
	if QueueExperimentation.getIsJoinNewServerButtonEnabled() then
		return Roact.createElement(ServerStatus, {
			anchorPoint = Vector2.new(0.5, 1),
			isSubjectToChinaPolicies = self.props.isSubjectToChinaPolicies,
			placeId = self.props.placeId,
			position = UDim2.fromScale(0.5, 1),
			size = UDim2.fromScale(1, 0.2),
			universeId = self.props.universeId,
		})
	end

	return nil
end

function LoadingScreen:renderMainWithProviders(p)
	return Roact.createElement(FoundationProvider, { colorMode = Foundation.Enums.ColorMode.Dark }, {
		Roact.createElement(LocalizationProvider, { localization = localization }, self:renderMain(p)),
	})
end

function LoadingScreen:render()
	return withStyle(function(p)
		return self.state.visible and Roact.createElement("Folder", {}, {
			BackgroundScreen = self:renderBackground(p),
			MainScreen = self:renderMainWithProviders(p),
		})
	end)
end

function LoadingScreen:willUpdate(_, _) end

function LoadingScreen:didMount()
	if FFlagLoadingScreenControlMilestones and self.props.milestones then
		self.props.milestones.record(LoadingScreenMilestones.Milestone.ScreenVisible)
	end
	RunService:SetRobloxGuiFocused(true)

	self.props.fetchUniverseId(self.props.placeId)

	self.props.fetchGameProductInfo(self.props.placeId)

	self.props.fetchSubjectToChinaPolicies()

	if FFlagLoadingScreenRatingBadge and self.props.ratingDisplay then
		local getCompact = self.props.ratingDisplay.getCompact
		self.disposeCompactEffect = Signals.createEffect(function(p)
			local compact = getCompact(p)
			if compact ~= self.state.ratingCompact then
				self:setState({ ratingCompact = compact })
			end
		end)
	end

	self:playAnimation(functions.FadeIn, {}, function()
		self.fadeinComplete = true
	end)

	if QueueExperimentation.isInExperiment() and ExperienceService:GetFollowUserId() > 0 and self.props.placeId > 0 then
		if ExperienceService:GetPlaceJoinState() == PlaceLauncherState.Queued then
			QueueExperimentation.logExposure()
		else
			self.placeJoinStateConnection = ExperienceService.PlaceJoinStateChanged:Connect(function(p)
				if p == PlaceLauncherState.Queued then
					QueueExperimentation.logExposure()
				end
			end)
		end
	end
end

function LoadingScreen:willUnmount()
	if FFlagLoadingScreenControlMilestones and self.props.milestones then
		self.props.milestones.abort(LoadingScreenMilestones.AbortReason.Unmounted)
	end
	ContextActionService:UnbindCoreAction("CancelGameLoad")
	RunService:SetRobloxGuiFocused(false)
	if self.disposeCompactEffect then
		self.disposeCompactEffect()
		self.disposeCompactEffect = nil
	end
	if not inputBeganConnection then
		inputBeganConnection = UserInputService.InputBegan:Connect(function()
			disconnectAndCloseHealthStat() -- inferred equivalent call
		end)
	end

	if QueueExperimentation.isInExperiment() and self.placeJoinStateConnection then
		self.placeJoinStateConnection:Disconnect()
		self.placeJoinStateConnection = nil
	end
end

LoadingScreen = RoactRodux.connect(function(data, p)
	return {
		productInfo = data.productInfo,
		isSubjectToChinaPolicies = data.isSubjectToChinaPolicies,
		placeId = data.gameIds and data.gameIds.placeId or p.placeId,
		universeId = data.gameIds and data.gameIds.universeId or 0,
		settings = data.settings,
	}
end, function(callback)
	return {
		fetchGameProductInfo = function(placeId)
			callback(GetGameProductInfo(placeId))
		end,
		fetchSubjectToChinaPolicies = function()
			callback(GetIsSubjectToChinaPolicies())
		end,
		fetchUniverseId = function(placeId)
			callback(GetUniverseId(createNetworking, placeId))
		end,
	}
end)(LoadingScreen)
return function(p)
	local ref = React.useRef(nil)
	ref.current = Responsive.usePreferredInput()

	return React.createElement(
		LoadingScreen,
		Cryo.Dictionary.join(p, { preferredInputRef = ref })
	)
end