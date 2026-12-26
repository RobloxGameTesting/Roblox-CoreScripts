local GuiService = game:GetService("GuiService")
local peekView = script:FindFirstAncestor("PeekView")
local parent = peekView.Parent
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local EventIngestService = game:GetService("EventIngestService")
local RunService = game:GetService("RunService")
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local RoactGamepad = require(parent.RoactGamepad)
local Focusable = RoactGamepad.Focusable
local RoactRodux = require(parent.RoactRodux)
local PeekViewState = require(script.Parent.PeekViewState)
local Scrim = require(script.Parent.Scrim)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local ExternalEventConnection = require(parent.RoactUtils).ExternalEventConnection
local ArgCheck = require(parent.ArgCheck)
local InputTypeConstants = require(parent.InputType).InputTypeConstants
local gamepadUtils = require(parent.InputUi).Gamepad.GamepadUtils
local getInputGroup = require(parent.InputType).getInputGroup
local peekViewDismissedEvent = require(script.Parent.analytics.peekViewDismissedEvent)
local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local object = eventIngest.new(EventIngestService)
local switchAccountScrimError = require(parent.UiShellEvents).switchAccountScrimError
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local usePeekViewFocusNavigationBindings = require(script.Parent.usePeekViewFocusNavigationBindings)

local GetFFlagEnablePeekViewStateOnMountParam = require(parent.SharedFlags).GetFFlagEnablePeekViewStateOnMountParam
local GetFIntPeekViewTransitionDelayTiming = require(parent.SharedFlags).GetFIntPeekViewTransitionDelayTiming
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader
local FFlagProfilePlatformPeekDraggerContrast = require(parent.SharedFlags).FFlagProfilePlatformPeekDraggerContrast
local defineFastFlag = game:DefineFastFlag("EnableFastScrollingFixTest", false)
local GetFFlagPreventSuperBriefPeekViewClose = require(parent.SharedFlags).GetFFlagPreventSuperBriefPeekViewClose
local defineFastFlag2 = game:DefineFastFlag("AXMigratePeekViewToFocusNavigation", false)
local defineFastFlag3 = game:DefineFastFlag("FixPeekViewAnimationJitter", false)
local FFlagPeekViewFixBriefHeightLayoutRace = require(parent.SharedFlags).FFlagPeekViewFixBriefHeightLayoutRace
local FFlagPeekViewFixFullHeightLayoutRace = require(parent.SharedFlags).FFlagPeekViewFixFullHeightLayoutRace

local rect = Rect.new(9, 9, 9, 9)
local iconsnavigationswipe = Images["icons/navigation/swipe"]

local duration = 0.1 * GetFIntPeekViewTransitionDelayTiming()

local Hidden = PeekViewState.Hidden
local Closed = PeekViewState.Closed
local SuperBrief = PeekViewState.SuperBrief
local Brief = PeekViewState.Brief
local Full = PeekViewState.Full
local Extended = PeekViewState.Extended

local PeekView = Roact.PureComponent:extend("PeekView")

PeekView.defaultProps = {
	superBriefViewContentHeight = nil,
	briefViewContentHeight = UDim.new(0.5, 0),
	fullViewContentHeight = if not defineFastFlag2 then UDim.new(1, 0) else nil,
	bottomDockedContainerHeight = 0,
	bottomDockedContainerContent = nil,
	elasticBehavior = Enum.ElasticBehavior.Always,
	hidden = false,
	showDraggerInClosedState = true,
	showDropShadow = true,
	stateOnMount = nil,
	mountAsFullView = false,
	mountAnimation = true,
	canDragFullViewToBrief = false,
	withNewThemeProvider = true,
	viewStateChanged = nil,
	briefToFullTransitionPercent = nil,
	peekHeaderClose = true,
	peekHeaderPositionYChange = nil,
	isScrollingEnabled = true,
	closeSignal = nil,
	hideDraggerInSuperBrief = false,
	minimizeToSuperBrief = false,
	customBackground = nil,
	shouldCaptureFocus = true,
	hasSolidDragger = true,
	draggerImageStyle = nil,
}

function PeekView:init()
	self.isMounted = false

	self.isTouched = false
	self.isInGoToState = false

	self.useReducedMotion = UserGameSettings.ReducedMotion

	self.viewType = Hidden
	self:setState({
		scrollableViewType = false,
		absoluteWindowSizeX = 0,
		absoluteWindowSizeY = 0,
		lastInputGroup = getInputGroup(UserInputService:GetLastInputType()),
		canvasGroupTransparency = 0,
	})

	self.containerFrameRef = Roact.createRef()
	self.clipFrameRef = Roact.createRef()
	self.shadowRef = Roact.createRef()
	self.fillingAreaRef = Roact.createRef()
	self.swipeScrollingFrameRef = Roact.createRef()
	self.bottomContainerRef = Roact.createRef()

	self.transitionPercent, self.setTransitionPercent = Roact.createBinding(0)

	function self.onAbsoluteWindowSizeChanged(p)
		if
			p.AbsoluteWindowSize.X ~= self.state.absoluteWindowSizeX
			or p.AbsoluteWindowSize.Y ~= self.state.absoluteWindowSizeY
		then
			self:setState({
				absoluteWindowSizeX = p.AbsoluteWindowSize.X,
				absoluteWindowSizeY = p.AbsoluteWindowSize.Y,
			})
		end
	end

	function self.withStyle(callback)
		if self.props.withNewThemeProvider then
			return UIBlox.Style.withStyle(callback)
		end

		return callback({
			Theme = {
				BackgroundDefault = {
					Color = Color3.fromRGB(35, 37, 39),
					Transparency = 0,
				},
				UIEmphasis = {
					Color = Color3.fromRGB(255, 255, 255),
					Transparency = 0.7,
				},
				DropShadow = {
					Color = Color3.fromRGB(0, 0, 0),
					Transparency = 0,
				},
			},
			Settings = { ReducedMotion = false },
		})
	end

	function self.inputBeganCallback(input)
		if not self.isMounted then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		self.isTouched = true
	end

	function self.inputEndedCallback(input)
		if not self.isMounted then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		self.isTouched = false
		self.checkGoTo()
	end

	function self.getViewSize(viewType)
		if viewType == Hidden then
			return UDim.new(0, 0)
		elseif viewType == Closed then
			return UDim.new(0, 0)
		elseif viewType == SuperBrief then
			if self.props.superBriefViewContentHeight then
				local superBriefViewContentHeight = self.props.superBriefViewContentHeight
				return UDim.new(
					superBriefViewContentHeight.Scale,
					superBriefViewContentHeight.Offset + 25
				)
			end
			return UDim.new(0, 0)
		elseif viewType == Brief then
			local briefViewContentHeight = self.props.briefViewContentHeight
			return UDim.new(briefViewContentHeight.Scale, briefViewContentHeight.Offset + 25)
		elseif viewType == Full then
			return self.props.fullViewContentHeight
		end

		return nil
	end

	function self.hasNilRefs(): boolean
		local current
		if defineFastFlag2 then
			current = self.props.swipeScrollingFrameRef.current
		else
			current = self.swipeScrollingFrameRef.current
		end

		local current2
		if defineFastFlag2 then
			current2 = self.props.containerFrameRef.current
		else
			current2 = self.containerFrameRef.current
		end
		local clipFrameRefCurrent = self.clipFrameRef.current
		local shadowRefCurrent = self.shadowRef.current
		local fillingAreaRefCurrent = self.fillingAreaRef.current

		return not (current and current2 and clipFrameRefCurrent and shadowRefCurrent and fillingAreaRefCurrent)
	end

	function self.reportRefStatus(callSite, current, current2, current3, current4, current5)
		switchAccountScrimError(object, "switchAccountScrimError", {
			callSite = callSite,
			swipeScrollingFrame = current and "true" or "nil",
			containerFrame = current2 and "true" or "nil",
			clipFrame = current3 and "true" or "nil",
			shadow = current4 and "true" or "nil",
			fillingArea = current5 and "true" or "nil",
		})
	end

	function self.reconcileRbxInstances(p: string?)
		local current
		if defineFastFlag2 then
			current = self.props.swipeScrollingFrameRef.current
		else
			current = self.swipeScrollingFrameRef.current
		end
		local y = current and current.CanvasPosition.Y or 0

		local current2
		if defineFastFlag2 then
			current2 = self.props.containerFrameRef.current
		else
			current2 = self.containerFrameRef.current
		end
		local clipFrameRefCurrent = self.clipFrameRef.current
		local shadowRefCurrent = self.shadowRef.current
		local fillingAreaRefCurrent = self.fillingAreaRef.current

		if self.hasNilRefs() then
			self.reportRefStatus(p, current, current2, clipFrameRefCurrent, shadowRefCurrent, fillingAreaRefCurrent)
			return
		end

		local x = current2.AbsoluteSize.X
		local y2 = current2.AbsoluteSize.Y

		clipFrameRefCurrent.Size = UDim2.new(0, x, 0, y)
		shadowRefCurrent.Size = UDim2.new(0, x, 0, 36)

		clipFrameRefCurrent.Position = UDim2.new(0, 0, 1, -y)
		shadowRefCurrent.Position = UDim2.new(0, 0, 1, -y - 30)

		current.Size = UDim2.new(0, x, 0, y2)
		current.Position = UDim2.new(0, 0, 0, -(y2 - y))

		fillingAreaRefCurrent.Size = UDim2.new(0, x, 0, y2)

		local current3 = self.bottomContainerRef.current
		if current3 then
			local bottomDockedContainerHeight = self.props.bottomDockedContainerHeight
			if clipFrameRefCurrent.AbsoluteSize.Y > 25 + bottomDockedContainerHeight then
				current3.Active = true
				current3.Position = UDim2.new(0, 0, 1, -bottomDockedContainerHeight)
			else
				current3.Active = false
				current3.Position = UDim2.new(0, 0, 1, -clipFrameRefCurrent.AbsoluteSize.Y + 25)
			end
		end

		self.transitionCallbacks()
		if self.props.peekHeaderPositionYChange then
			self.props.peekHeaderPositionYChange(y)
		end
	end

	function self.updateSwipeScrollingFrame()
		local viewSize = self.getViewSize(self.viewType)

		local current
		if defineFastFlag2 then
			current = self.props.containerFrameRef.current and self.props.swipeScrollingFrameRef.current
		else
			current = self.containerFrameRef.current and self.swipeScrollingFrameRef.current
		end

		if viewSize and current then
			local current2
			if defineFastFlag2 then
				current2 = self.props.containerFrameRef.current
			else
				current2 = self.containerFrameRef.current
			end
			local y = current2.AbsoluteSize.Y

			local current3
			if defineFastFlag2 then
				current3 = self.props.swipeScrollingFrameRef.current
			else
				current3 = self.swipeScrollingFrameRef.current
			end
			local y2 = y * viewSize.Scale + viewSize.Offset
			if current3.CanvasPosition.Y ~= y2 then
				current3.CanvasPosition = Vector2.new(0, y2)
				if self.props.peekHeaderPositionYChange then
					self.props.peekHeaderPositionYChange(y2)
				end
			end
		end
	end

	function self.onContainerFrameAbsoluteSizeChanged()
		if not self.isMounted then
			return
		end

		self.reconcileRbxInstances("onContainerFrameAbsoluteSizeChanged")
		if defineFastFlag3 then
			if not self:isAnimating() or self.viewType ~= Hidden then
				self.updateSwipeScrollingFrame()
			end
		else
			self.updateSwipeScrollingFrame()
		end
	end

	if FFlagPeekViewFixFullHeightLayoutRace then
		function self.reapplyFullViewHeight()
			local current
			if defineFastFlag2 then
				current = self.props.swipeScrollingFrameRef.current
			else
				current = self.swipeScrollingFrameRef.current
			end

			local current2
			if defineFastFlag2 then
				current2 = self.props.containerFrameRef.current
			else
				current2 = self.containerFrameRef.current
			end
			if not current or not current2 then
				return
			end

			local dy = current.AbsoluteCanvasSize.Y - current.AbsoluteWindowSize.Y

			local fullViewY
			if defineFastFlag2 then
				fullViewY = self.props.getFullViewY()
			else
				fullViewY = self.getFullViewY()
			end
			local y = math.min(fullViewY, dy)
			if y > current.CanvasPosition.Y then
				current.CanvasPosition = Vector2.new(0, y)
			end
		end
	end

	if FFlagPeekViewFixBriefHeightLayoutRace or FFlagPeekViewFixFullHeightLayoutRace then
		function self.onAbsoluteCanvasSizeChanged()
			if not self.isMounted or self:isAnimating() or self.isTouched then
				return
			end
			if FFlagPeekViewFixFullHeightLayoutRace then
				if self.viewType == Full then
					self.reapplyFullViewHeight()
					return
				elseif not FFlagPeekViewFixBriefHeightLayoutRace then
					return
				end
			end
			if self.viewType ~= Brief and self.viewType ~= SuperBrief then
				return
			end

			local viewSize = self.getViewSize(self.viewType)
			if not viewSize then
				return
			end

			local current
			if defineFastFlag2 then
				current = self.props.swipeScrollingFrameRef.current
			else
				current = self.swipeScrollingFrameRef.current
			end

			local current2
			if defineFastFlag2 then
				current2 = self.props.containerFrameRef.current
			else
				current2 = self.containerFrameRef.current
			end
			if not current or not current2 then
				return
			end

			local y = current2.AbsoluteSize.Y * viewSize.Scale + viewSize.Offset
			local dy = current.AbsoluteCanvasSize.Y - current.AbsoluteWindowSize.Y
			if y > current.CanvasPosition.Y and y <= dy then
				current.CanvasPosition = Vector2.new(0, y)
			end
		end
	end

	function self.onSwipeScrollingFrameCanvasPositionChanged()
		if not self.isMounted then
			return
		end

		local current
		if defineFastFlag2 then
			current = self.props.swipeScrollingFrameRef.current
		else
			current = self.swipeScrollingFrameRef.current
		end
		local y = current.CanvasPosition.Y
		if y ~= math.floor(y) then
			if not defineFastFlag then
				if GetFFlagPreventSuperBriefPeekViewClose() then
					local y2 = math.floor(y + 0.5)

					if self.viewType == PeekViewState.SuperBrief and self.props.minimizeToSuperBrief then
						local superBriefViewY = self.getSuperBriefViewY()
						if superBriefViewY ~= nil and y2 ~= nil and y2 < superBriefViewY then
							y2 = superBriefViewY
						end
					end
					current.CanvasPosition = Vector2.new(0, y2)
				else
					current.CanvasPosition = Vector2.new(0, math.floor(y + 0.5))
				end
			end

			if self.props.peekHeaderPositionYChange then
				self.props.peekHeaderPositionYChange(y)
			end
			if not defineFastFlag then
				return
			end
		end

		self.reconcileRbxInstances("onSwipeScrollingFrameCanvasPositionChanged")
		if self.state.lastInputGroup ~= InputTypeConstants.Gamepad then
			self.checkGoTo()
		end
	end

	function self.getBriefViewY()
		local y
		if defineFastFlag2 then
			y = self.props.containerFrameRef.current.AbsoluteSize.Y
		else
			y = self.containerFrameRef.current.AbsoluteSize.Y
		end
		local briefViewContentHeight = self.props.briefViewContentHeight
		return y * briefViewContentHeight.Scale + briefViewContentHeight.Offset + 25
	end

	function self.getSuperBriefViewY()
		if defineFastFlag2 then
			if not self.props.superBriefViewContentHeight or not self.props.containerFrameRef:getValue() then
				return nil
			end
		elseif not self.props.superBriefViewContentHeight or not self.containerFrameRef:getValue() then
			return nil
		end

		local y
		if defineFastFlag2 then
			y = self.props.containerFrameRef:getValue().AbsoluteSize.Y
		else
			y = self.containerFrameRef:getValue().AbsoluteSize.Y
		end
		local superBriefViewContentHeight = self.props.superBriefViewContentHeight
		return y * superBriefViewContentHeight.Scale + superBriefViewContentHeight.Offset + 25
	end

	function self.getFullViewY()
		local y = self.containerFrameRef.current.AbsoluteSize.Y
		return y * self.props.fullViewContentHeight.Scale + self.props.fullViewContentHeight.Offset
	end

	function self.transitionCallbacks()
		local briefToFullTransitionPercent = self.props.briefToFullTransitionPercent

		local current
		if defineFastFlag2 then
			current = self.props.swipeScrollingFrameRef.current
		else
			current = self.swipeScrollingFrameRef.current
		end
		local y = current.CanvasPosition.Y
		local briefViewY = self.getBriefViewY()

		local fullViewY = if defineFastFlag2 then self.props.getFullViewY() else self.getFullViewY()
		local difference = fullViewY - briefViewY
		local transitionPercent = 0
		if y > briefViewY and y <= fullViewY then
			transitionPercent = (y - briefViewY) / difference
		elseif y > fullViewY then
			transitionPercent = 1
		end

		self.setTransitionPercent(transitionPercent)

		if briefToFullTransitionPercent then
			briefToFullTransitionPercent(transitionPercent)
		end
	end

	function self.checkGoTo()
		if self.isInGoToState then
			return
		end

		if self.isTouched then
			return
		end

		local current
		if defineFastFlag2 then
			current = self.props.swipeScrollingFrameRef.current
		else
			current = self.swipeScrollingFrameRef.current
		end
		if current and self.state.absoluteWindowSizeX == 0 and self.state.absoluteWindowSizeY == 0 then
			return
		end

		local briefViewY = self.getBriefViewY()
		local superBriefViewY = self.getSuperBriefViewY()

		local fullViewY = if defineFastFlag2 then self.props.getFullViewY() else self.getFullViewY()

		if briefViewY > fullViewY then
			return
		end

		if superBriefViewY and briefViewY < superBriefViewY then
			return
		end

		local y = current.AbsoluteWindowSize.Y + 25 + self.props.bottomDockedContainerHeight

		local y2 = current.AbsoluteCanvasSize.Y or current.CanvasSize.Y.Offset
		if y > y2 then
			return
		end

		local y3 = current.ScrollVelocity.Y
		local flag = y3 < 0
		local flag2 = y3 > 0
		local y4 = current.CanvasPosition.Y

		local flag3 = self.viewType == PeekViewState.Brief and y4 == briefViewY
		local flag4 = self.viewType == PeekViewState.Full and y4 == fullViewY
		if (flag3 or flag4) and y3 == 0 then
			return
		end

		if
			FFlagPeekViewFixFullHeightLayoutRace
			and self.viewType == Full
			and y4 <= briefViewY
			and y4 > current.AbsoluteCanvasSize.Y - current.AbsoluteWindowSize.Y - 1
		then
			return
		end

		if y4 > fullViewY then
			self:handleCurYAboveFullViewY(flag)
		elseif y4 > briefViewY and y4 <= fullViewY then
			self:handleCurYFromBriefToFull(y4, y3, flag, flag2)
		elseif superBriefViewY then
			if superBriefViewY < y4 and briefViewY >= y4 then
				self:handleCurYFromSuperBriefToBrief(
					y4,
					superBriefViewY,
					y3,
					flag,
					flag2
				)
			elseif superBriefViewY >= y4 then
				self:handleCurYFromClosedToSuperBrief(
					y4,
					superBriefViewY,
					y3,
					flag2,
					flag
				)
			end
		elseif briefViewY >= y4 then
			self:handleCurYFromClosedToBrief(y4, flag2, flag)
		end
	end

	function self.onPeekHeaderActivated()
		if self.viewType == Closed then
			self.goTo(Brief)
		elseif self.viewType == Brief then
			self.goTo(Full)
		elseif self.viewType == SuperBrief then
			self.goTo(Brief)
		elseif self.viewType == Full then
			if self.props.peekHeaderClose then
				self.goTo(Closed, nil, nil, {
					dismissMethod = peekViewDismissedEvent.dismissMethodEnum.handleTap,
				})
			else
				self.goTo(Brief)
			end
		end
	end

	function self.setViewType(viewType, options)
		if self.goToAnimationConnection then
			self.goToAnimationConnection:disconnect()
			self.goToAnimationConnection = nil
		end
		self.isInGoToState = false
		self.clipFrameRef.current.Active = false

		local viewType2 = self.viewType
		if viewType2 ~= viewType then
			self.viewType = viewType
			local scrollableViewType = self.viewType == Extended or self.viewType == Full
			self:setState({ scrollableViewType = scrollableViewType })

			local viewStateChanged = self.props.viewStateChanged
			if viewStateChanged then
				viewStateChanged(viewType, viewType2, options or {})
			end
		end

		self.updateSwipeScrollingFrame()
	end

	function self.goTo(viewType, p, flag, p2)
		if self.viewType == viewType then
			return
		end

		if ArgCheck.isEqual(self.isInGoToState, false, "self.isInGoToState") then
			return
		end

		if ArgCheck.isEqual(self.goToAnimationConnection, nil, "self.goToAnimationConnection") then
			return
		end

		self.isInGoToState = true
		if defineFastFlag2 then
			self.props.swipeScrollingFrameRef:getValue().ScrollVelocity = Vector2.new(0, 0)
		else
			self.swipeScrollingFrameRef:getValue().ScrollVelocity = Vector2.new(0, 0)
		end
		self.clipFrameRef.current.Active = true

		if p == false then
			self.setViewType(viewType, p2)

			if viewType == Full then
				self:adjustScrollingFramePosition()
			end
		else
			local startTime = tick()

			if flag then
				if viewType ~= Closed then
					self.setViewType(viewType, p2)

					if viewType == Full then
						self:adjustScrollingFramePosition()
					end
				end

				self:setState({
					canvasGroupTransparency = if viewType == Closed then 0 else 1,
				})
				self.goToAnimationConnection = RunService.RenderStepped:Connect(function()
					if not self.isMounted then
						return
					end
					if viewType == Full then
						self.updateSwipeScrollingFrame()
					end

					local elapsed = tick() - startTime

					if elapsed >= 0.35 then
						self:setState({
							canvasGroupTransparency = if viewType == Closed then 1 else 0,
						})

						self.setViewType(viewType, p2)

						if viewType == Full then
							self:adjustScrollingFramePosition()
						end
						return
					end

					self:setState({
						canvasGroupTransparency = if viewType == Closed then elapsed / 0.35 else 1 - elapsed / 0.35,
					})
				end)
			else
				self:setState({
					canvasGroupTransparency = if viewType == Closed then 1 else 0,
				})

				self.goToAnimationConnection = RunService.RenderStepped:Connect(function()
					if not self.isMounted then
						return
					end

					local elapsed = tick() - startTime
					if viewType ~= Brief or elapsed >= duration then
						if defineFastFlag2 then
							self.props.swipeScrollingFrameRef:getValue().ScrollVelocity = Vector2.new(0, 0)
						else
							self.swipeScrollingFrameRef:getValue().ScrollVelocity = Vector2.new(0, 0)
						end

						local current
						if defineFastFlag2 then
							current = self.props.swipeScrollingFrameRef.current
						else
							current = self.swipeScrollingFrameRef.current
						end

						local y
						if defineFastFlag2 then
							y = self.props.containerFrameRef.current.AbsoluteSize.Y
						else
							y = self.containerFrameRef.current.AbsoluteSize.Y
						end
						local notNil = ArgCheck.isNotNil(self.getViewSize(viewType), "self.goTo.viewSize")
						local sum = y * notNil.Scale + notNil.Offset
						if viewType == Brief then
							elapsed -= duration
						end

						if elapsed >= 0.35 then
							self.setViewType(viewType, p2)

							if viewType == Full then
								self:adjustScrollingFramePosition()
							end
							return
						end

						local y2 = current.CanvasPosition.Y
						current.CanvasPosition = Vector2.new(0, y2 + (sum - y2) * math.sin(elapsed * 2.468394227820552))
					end
				end)
			end
		end
	end

	self.selectedCoreObjectConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject"):connect(function()
		if defineFastFlag2 then
			if
				self.props.swipeScrollingFrameRef.current
				and self.state.lastInputGroup == InputTypeConstants.Gamepad
			then
				self:adjustScrollingFramePosition()
			end
		elseif self.swipeScrollingFrameRef.current and self.state.lastInputGroup == InputTypeConstants.Gamepad then
			self:adjustScrollingFramePosition()
		end
	end)
end

function PeekView:handleCurYAboveFullViewY(flag)
	if self.viewType ~= Full and self.viewType ~= Extended then
		if flag then
			self.goTo(Full)
		else
			self.setViewType(Extended)
		end
	elseif self.viewType == Full then
		self.setViewType(Extended)
	end
end

function PeekView:handleCurYFromBriefToFull(y, y2, flag, flag2)
	local canDragFullViewToBrief = self.props.canDragFullViewToBrief
	local minimizeToSuperBrief = self.props.minimizeToSuperBrief

	local value
	if defineFastFlag2 then
		value = self.props.swipeScrollingFrameRef:getValue()
	else
		value = self.swipeScrollingFrameRef:getValue()
	end
	local briefViewY = self.getBriefViewY()
	local fullViewY = if defineFastFlag2 then self.props.getFullViewY() else self.getFullViewY()
	local difference = fullViewY - briefViewY
	if self.viewType == Full then
		local dy = value.AbsoluteCanvasSize.Y - value.AbsoluteWindowSize.Y
		if y > dy - 1 then
			return
		end

		if flag2 or y < briefViewY + difference * 0.8 then
			local v = flag2 and y2 > 500
			if canDragFullViewToBrief and (not v or minimizeToSuperBrief) then
				self.goTo(Brief)
			else
				self.goTo(Closed, nil, nil, {
					dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
				})
			end
		end
	elseif self.viewType == Extended then
		if not flag2 or y < briefViewY + difference * 0.8 or y2 > -1 then
			self.goTo(Full)
		end
	elseif flag or y > briefViewY + difference * 0.2 then
		self.goTo(Full)
	else
		self.goTo(Brief)
	end
end

function PeekView:handleCurYFromSuperBriefToBrief(y, superBriefViewY, y2, flag, flag2)
	local canDragFullViewToBrief = self.props.canDragFullViewToBrief
	local minimizeToSuperBrief = self.props.minimizeToSuperBrief
	local fullViewY = if defineFastFlag2 then self.props.getFullViewY() else self.getFullViewY()
	local difference = fullViewY - superBriefViewY
	if self.viewType == Full then
		if flag2 or y < superBriefViewY + difference * 0.8 then
			local v = flag2 and y2 > 500
			if canDragFullViewToBrief and (not v or minimizeToSuperBrief) then
				self.goTo(SuperBrief)
			else
				self.goTo(Closed, nil, nil, {
					dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
				})
			end
		else
			self.goTo(Brief)
		end
	elseif self.viewType == Extended then
		if not flag2 or y < superBriefViewY + difference * 0.8 or y2 > -1 then
			self.goTo(Brief)
		end
	elseif flag or y > superBriefViewY + difference * 0.2 then
		self.goTo(Brief)
	else
		local v = flag2 and y2 > 500
		if canDragFullViewToBrief and (not v or minimizeToSuperBrief) then
			self.goTo(SuperBrief)
		else
			self.goTo(Closed, nil, nil, {
				dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
			})
		end
	end
end

function PeekView:handleCurYFromClosedToSuperBrief(y, superBriefViewY, y2, flag, flag2)
	local v = superBriefViewY - 0
	local minimizeToSuperBrief = self.props.minimizeToSuperBrief
	if self.viewType == SuperBrief then
		if (flag or y < v * 0.8) and not minimizeToSuperBrief then
			self.goTo(Closed, nil, nil, {
				dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
			})
		else
			self.goTo(SuperBrief)
		end
	elseif not (flag and y2 > 500) and (flag2 or y > v * 0.8) or minimizeToSuperBrief then
		self.goTo(SuperBrief)
	else
		self.goTo(Closed, nil, nil, {
			dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
		})
	end
end

function PeekView:handleCurYFromClosedToBrief(y, flag, flag2)
	local briefViewY = self.getBriefViewY()
	local v = briefViewY - 0
	if self.viewType == Brief then
		if flag or y < 0 + v * 0.8 then
			self.goTo(Closed, nil, nil, {
				dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
			})
		else
			self.goTo(Brief)
		end
	elseif flag2 or y > 0 + v * 0.2 then
		self.goTo(Brief)
	else
		self.goTo(Closed, nil, nil, {
			dismissMethod = peekViewDismissedEvent.dismissMethodEnum.swipe,
		})
	end
end

function PeekView:adjustScrollingFramePosition()
	local selectedCoreObject = GuiService.SelectedCoreObject
	if
		not selectedCoreObject
		or not self.props.contentFrameRef
		or not selectedCoreObject:IsDescendantOf(self.props.contentFrameRef.current)
	then
		return
	end

	local current
	if defineFastFlag2 then
		current = self.props.swipeScrollingFrameRef.current
	else
		current = self.swipeScrollingFrameRef.current
	end
	if self.viewType ~= Extended and self.viewType ~= Full then
		local notNil = ArgCheck.isNotNil(self.getViewSize(self.viewType), "self.adjustScrollingFramePosition.viewSize")
		current.CanvasPosition = Vector2.new(current.CanvasPosition.X, notNil.Offset)
	else
		local y = selectedCoreObject.AbsolutePosition.Y - self.props.topBarHeight
		local y2 = selectedCoreObject.AbsoluteSize.Y
		local y3 = current.AbsoluteWindowSize.Y
		local difference = y3 - (y + y2)
		local y4 = current.CanvasPosition.Y
		if difference < self.props.bottomDockedContainerHeight then
			y4 = y4 + self.props.bottomDockedContainerHeight - difference
		else
			local sum = y + y2 + (y4 - y3)
			if sum < y3 - self.props.bottomDockedContainerHeight then
				y4 = y3
			end
		end
		local y5 = current.AbsoluteCanvasSize.Y or current.CanvasSize.Y.Offset

		y4 = math.max(0, math.min(y4, y5 - current.AbsoluteWindowSize.Y))
		current.CanvasPosition = Vector2.new(current.CanvasPosition.X, y4)
	end
end

function PeekView:handleThumbstickInput(input, p)
	local position = input.Position
	local value = self.swipeScrollingFrameRef:getValue()
	if self.containerFrameRef:getValue() and value then
		local y = value.CanvasPosition.Y
		local stickByDeadzone = gamepadUtils.normalizeStickByDeadzone(position)
		local y2 = y + p * -stickByDeadzone.Y * 1000
		if self.getFullViewY() < y2 then
			value.CanvasPosition = Vector2.new(0, y2)
		end
	end
end

function PeekView:renderWithStyle(p)
	local children = self.props[Roact.Children]

	local bottomDockedContainerHeight = self.props.bottomDockedContainerHeight
	local bottomDockedContainerContent = self.props.bottomDockedContainerContent
	local scrollableViewType = self.props.thumbstickScrollEnabled and self.state.scrollableViewType

	local color = p.Theme.BackgroundContrast.Color

	local v = FFlagProfilePlatformNewProfileHeader and not self.props.hasSolidDragger
	local color2, transparency

	if FFlagProfilePlatformPeekDraggerContrast then
		local draggerImageStyle = self.props.draggerImageStyle
		color2 = if draggerImageStyle then draggerImageStyle.Color3 else p.Theme.UIEmphasis.Color
		if draggerImageStyle then
			transparency = draggerImageStyle.Transparency
		else
			transparency = p.Theme.UIEmphasis.Transparency
		end
	else
		color2 = p.Theme.UIEmphasis.Color
		transparency = p.Theme.UIEmphasis.Transparency
	end

	local function getDraggerTransparency()
		local current
		if defineFastFlag2 then
			current = self.props.swipeScrollingFrameRef.current
		else
			current = self.swipeScrollingFrameRef.current
		end
		if not current then
			return transparency
		end

		local y = current.CanvasPosition.Y
		local briefViewY = self.getBriefViewY()

		local fullViewY = if defineFastFlag2 then self.props.getFullViewY() else self.getFullViewY()

		local clamped = math.max(0, math.min(1, (y - briefViewY) / (fullViewY - briefViewY)))
		return transparency + clamped * (1 - transparency)
	end

	local imageTransparency = if v then getDraggerTransparency() else transparency

	local peekHeader = Roact.createElement("TextButton", {
		Text = "",
		LayoutOrder = 3,
		ZIndex = 3,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 25),
		[Roact.Event.Activated] = self.onPeekHeaderActivated,
		Selectable = false,
	}, {
		Dragger = if self.props.hideDraggerInSuperBrief and self.props.peekViewState == SuperBrief
			then nil
			else Roact.createElement(ImageSetLabel, {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 36, 0, 36),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Image = iconsnavigationswipe,
				ImageColor3 = color2,
				ImageTransparency = imageTransparency,
				Active = false,
			}),
	})

	local clipFrame = Roact.createElement(
		Focusable.Frame,
		{
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			[Roact.Ref] = self.clipFrameRef,
			restorePreviousChildFocus = true,
			inputBindings = if not defineFastFlag2 and scrollableViewType
				then {
					ScrollPeekView = RoactGamepad.Input.onStep(Enum.KeyCode.Thumbstick2, function(a, b)
						self:handleThumbstickInput(a, b)
					end),
				}
				else nil,
		},
		{
			SwipeScrollingFrame = Roact.createElement(
				"ScrollingFrame",
				{
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					Selectable = false,
					CanvasSize = UDim2.fromScale(1, 0),
					Active = true,
					BackgroundTransparency = 1,
					ZIndex = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 0,
					ClipsDescendants = false,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ElasticBehavior = self.props.elasticBehavior,
					ScrollingEnabled = self.props.isScrollingEnabled,
					[Roact.Ref] =
						if defineFastFlag2 then self.props.swipeScrollingFrameRef else self.swipeScrollingFrameRef,
					[Roact.Change.CanvasPosition] = self.onSwipeScrollingFrameCanvasPositionChanged,
					[Roact.Change.AbsoluteWindowSize] = self.onAbsoluteWindowSizeChanged,
					[Roact.Change.AbsoluteCanvasSize] = if FFlagPeekViewFixBriefHeightLayoutRace or FFlagPeekViewFixFullHeightLayoutRace
						then self.onAbsoluteCanvasSizeChanged
						else nil,
				},
				{
					UIListLayout = Roact.createElement("UIListLayout", {
						Padding = UDim.new(0, 0),
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Top,
					}),
					FillingArea = Roact.createElement("Frame", {
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Active = false,
						[Roact.Ref] = self.fillingAreaRef,
					}),
					BackgroundFrame = Roact.createElement("Frame", {
						LayoutOrder = 2,
						ZIndex = 1,

						Size = UDim2.new(1, 0, 0, 0),
						Active = false,
					}, {
						BackgroundImage = Roact.createElement(ImageSetLabel, {
							Size = UDim2.new(1, 0, 0, 9999),
							BackgroundTransparency = 0,
							BorderSizePixel = 0,
							ScaleType = Enum.ScaleType.Slice,
							SliceCenter = rect,
							BackgroundColor3 =
								if self.props.customBackground then self.props.customBackground else color,
							Active = false,
						}),
					}),

					PeekHeader = if FFlagProfilePlatformNewProfileHeader and not self.props.hasSolidDragger
						then nil
						else peekHeader,

					ContentFrame = Roact.createElement(
						Focusable.Frame,
						{
							LayoutOrder = 4,
							ZIndex = 2,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							ClipsDescendants = false,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							[Roact.Ref] = self.props.contentFrameRef,
							restorePreviousChildFocus = true,
							onFocusGained = function()
								if self.viewType == Brief and self.props.peekViewState ~= Full then
									self.goTo(Full)
								end
							end,
						},
						if FFlagProfilePlatformNewProfileHeader and not self.props.hasSolidDragger then {
							PeekHeader = peekHeader,
							Content = Roact.createElement("Frame", {
								LayoutOrder = 2,
								BackgroundTransparency = 1,
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
							}, children),
						} else children
					),

					BottomContainerPlaceHolder = bottomDockedContainerHeight > 0 and Roact.createElement("Frame", {
						LayoutOrder = 5,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, bottomDockedContainerHeight),
						Active = false,
					}),
				}
			),
			BottomContainer = bottomDockedContainerHeight > 0 and Roact.createElement("Frame", {
				Active = true,
				ZIndex = 2,
				Size = UDim2.new(1, 0, 0, bottomDockedContainerHeight),
				BackgroundTransparency = 1,
				[Roact.Ref] = self.bottomContainerRef,
			}, bottomDockedContainerContent),
		}
	)

	return Roact.createFragment({
		DropShadowBackground = Roact.createElement("Frame", {
			ZIndex = 0,
			Visible = self.props.showDropShadow,
			[Roact.Ref] = self.shadowRef,
		}, {
			UIGradient = Roact.createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, p.Theme.DropShadow.Color),
					ColorSequenceKeypoint.new(1, p.Theme.DropShadow.Color),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0.7),
				}),
			}),
		}),
		ClipFrameContainer = if self.props.shouldCaptureFocus
			then Roact.createElement(FocusNavigableSurfaceWrapper, {
				surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PeekView,
				isIsolated = true,
			}, { ClipFrame = clipFrame })
			else nil,
		ClipFrame = if not self.props.shouldCaptureFocus then clipFrame else nil,
		InputBegan = Roact.createElement(ExternalEventConnection, {
			event = UserInputService.InputBegan,
			callback = self.inputBeganCallback,
		}),
		InputEnded = Roact.createElement(ExternalEventConnection, {
			event = UserInputService.InputEnded,
			callback = self.inputEndedCallback,
		}),
	})
end

function PeekView:render()
	return self.withStyle(function(p)
		local children
		if self.useReducedMotion then
			children = Roact.createElement("CanvasGroup", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				GroupTransparency = self.state.canvasGroupTransparency,
			}, { self:renderWithStyle(p) })
		else
			children = self:renderWithStyle(p)
		end

		if self.props.hasScrim then
			return Roact.createElement(Scrim, {
				[Roact.Ref] = if defineFastFlag2 then self.props.containerFrameRef else self.containerFrameRef,
				onActivated = function()
					if self.isInGoToState then
						return
					end

					self.goTo(Closed, nil, nil, {
						dismissMethod = peekViewDismissedEvent.dismissMethodEnum.scrimTap,
					})
				end,
				onSizeChanged = self.onContainerFrameAbsoluteSizeChanged,
			}, children)
		end
		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			[Roact.Ref] = if defineFastFlag2 then self.props.containerFrameRef else self.containerFrameRef,
			[Roact.Change.AbsoluteSize] = self.onContainerFrameAbsoluteSizeChanged,
		}, children)
	end)
end

function PeekView:didMount()
	self.isMounted = true

	if self.props.closeSignal then
		self.closeSignalConnection = self.props.closeSignal:connect(function()
			if not self.isInGoToState then
				self.goTo(Closed, true, self.useReducedMotion)
			end
		end)
	end

	local hidden = self.props.hidden

	local mountAsFullView = self.props.mountAsFullView
	local mountAnimation = self.props.mountAnimation
	local stateOnMount = if GetFFlagEnablePeekViewStateOnMountParam() then self.props.stateOnMount else nil

	if not hidden then
		if mountAsFullView then
			self.goTo(Full, mountAnimation, self.useReducedMotion)
		elseif stateOnMount ~= nil then
			self.goTo(stateOnMount, mountAnimation, self.useReducedMotion)
		else
			self.goTo(Brief, mountAnimation, self.useReducedMotion)
		end
	end

	self:setState({ lastInputGroup = getInputGroup(UserInputService:GetLastInputType()) })
	UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
		self:setState({ lastInputGroup = getInputGroup(lastInputType) })
	end)
end

function PeekView:isAnimating(): boolean
	return self.goToAnimationConnection ~= nil
end

function PeekView:didUpdate(data, p)
	if
		p.absoluteWindowSizeX ~= self.state.absoluteWindowSizeX
		or p.absoluteWindowSizeY ~= self.state.absoluteWindowSizeY
	then
		self.reconcileRbxInstances("didUpdate")

		if not self:isAnimating() then
			self.updateSwipeScrollingFrame()
		end
	end

	if data.bottomDockedContainerHeight ~= self.props.bottomDockedContainerHeight then
		self.onContainerFrameAbsoluteSizeChanged()
	end
	if data.briefViewContentHeight ~= self.props.briefViewContentHeight and not self:isAnimating() then
		self.updateSwipeScrollingFrame()
	end

	if data.hidden == false and self.props.hidden == true then
		self.goTo(Hidden)
	elseif data.hidden == true and self.props.hidden == false then
		self.goTo(Brief)
	end

	local peekViewState = self.props.peekViewState

	local isInGoToState = self.isInGoToState

	if
		peekViewState ~= data.peekViewState
		and self.viewType == data.peekViewState
		and peekViewState ~= Extended
		and not isInGoToState
	then
		self.goTo(self.props.peekViewState)
	end
end

function PeekView:willUnmount()
	self.isMounted = false

	if self.closeSignalConnection then
		self.closeSignalConnection:disconnect()
		self.closeSignalConnection = nil
	end

	if self.goToAnimationConnection then
		self.goToAnimationConnection:disconnect()
		self.goToAnimationConnection = nil
	end

	if self.selectedCoreObjectConnection then
		self.selectedCoreObjectConnection:disconnect()
		self.selectedCoreObjectConnection = nil
	end
end

local function mapStateToProps(props, _)
	return {
		topBarHeight = props.TopBar and props.TopBar.topBarHeight or 0,
	}
end

local function PeekViewContainer(props)
	local ref = React.useRef(nil)
	if props.scrollingFrameRef then
		ref = props.scrollingFrameRef
	end
	local ref2 = React.useRef(nil)

	local fullViewContentHeight = if props.fullViewContentHeight then props.fullViewContentHeight else UDim.new(1, 0)

	local getFullViewY = React.useCallback(function()
		local y = ref2.current.AbsoluteSize.Y
		return y * fullViewContentHeight.Scale + fullViewContentHeight.Offset
	end, { fullViewContentHeight, ref2 })

	local callback = React.useCallback(function(p, p2: number)
		local position = p.Position
		local value = ref:getValue()

		if ref2:getValue() and value then
			local y = value.CanvasPosition.Y
			local stickByDeadzone = gamepadUtils.normalizeStickByDeadzone(position)
			local y2 = y + p2 * -stickByDeadzone.Y * 1000

			if getFullViewY() < y2 then
				value.CanvasPosition = Vector2.new(0, y2)
			end
		end
	end, { getFullViewY, ref, ref2 })

	usePeekViewFocusNavigationBindings(callback)

	return React.createElement(
		PeekView,
		Cryo.Dictionary.join(props, {
			swipeScrollingFrameRef = ref,
			containerFrameRef = ref2,
			fullViewContentHeight = fullViewContentHeight,
			getFullViewY = getFullViewY,
		})
	)
end

PeekView = RoactRodux.connect(mapStateToProps, nil)(PeekView)

if defineFastFlag2 then
	return PeekViewContainer
end

return PeekView