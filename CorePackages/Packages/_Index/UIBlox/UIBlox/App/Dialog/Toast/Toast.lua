local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local SlidingDirection = require(parent4.Core.Animation.Enum.SlidingDirection)
local SlidingContainer = require(parent4.Core.Animation.SlidingContainer)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local StateTable = require(parent4.StateTable.StateTable)
local ButtonType = require(parent3.Button.Enum.ButtonType)

local AnimationState = require(parent.Enum.AnimationState)
local InformativeToast = require(parent.InformativeToast)
local InteractiveToast = require(parent.InteractiveToast)
local ToastContainer = require(parent.ToastContainer)

local Toast = Roact.PureComponent:extend("Toast")

Toast.validateProps = t.strictInterface({
	anchorPoint = t.optional(t.Vector2),

	duration = t.optional(t.number),

	layoutOrder = t.optional(t.integer),

	position = t.optional(t.UDim2),

	show = t.optional(t.boolean),

	size = t.optional(t.UDim2),
	springOptions = t.optional(t.table),

	toastContent = t.strictInterface({
		buttonText = t.optional(t.string),

		iconColorStyle = t.optional(validateColorInfo),

		iconImage = t.optional(t.union(t.table, t.string, t.callback)),

		iconSize = t.optional(t.Vector2),

		iconChildren = t.optional(t.table),

		onActivated = t.optional(t.callback),

		onAppeared = t.optional(t.callback),

		onDismissed = t.optional(t.callback),

		swipeUpDismiss = t.optional(t.boolean),

		toastSubtitle = t.optional(t.string),

		sequenceNumber = t.optional(t.integer),

		toastTitle = t.string,

		buttonType = t.optional(ButtonType.isEnumValue),

		onTouchSwipeUp = t.optional(t.callback),
	}),
})

Toast.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0),
	position = UDim2.new(0.5, 0, 0, 20),
	show = true,
}

local function toastContentEqual(toastContent, toastContent2): boolean
	if
		toastContent.iconColorStyle ~= toastContent2.iconColorStyle
		or toastContent.iconImage ~= toastContent2.iconImage
		or toastContent.iconSize ~= toastContent2.iconSize
		or toastContent.iconChildren ~= toastContent2.iconChildren
		or toastContent.onActivated ~= toastContent2.onActivated
		or toastContent.onDismissed ~= toastContent2.onDismissed
		or toastContent.sequenceNumber ~= toastContent2.sequenceNumber
		or toastContent.swipeUpDismiss ~= toastContent2.swipeUpDismiss
		or toastContent.toastSubtitle ~= toastContent2.toastSubtitle
		or toastContent.toastTitle ~= toastContent2.toastTitle
	then
		return false
	end
	return true
end

function Toast:init()
	self.isMounted = false

	self.currentToastContent = self.props.toastContent

	function self.onActivated()
		self.stateTable.events.Activated({ activated = true })
	end

	function self.onAppeared()
		if self.currentToastContent.onAppeared then
			self.currentToastContent.onAppeared()
		end
		local duration = self.props.duration
		if duration and duration > 0 then
			local currentToastContent = self.currentToastContent
			delay(duration, function()
				if currentToastContent == self.currentToastContent then
					self.stateTable.events.AutoDismiss()
				end
			end)
		end
	end

	function self.onComplete()
		local duration = self.props.duration

		if self.state.currentState == AnimationState.Appearing and duration and duration <= 0 then
			self.stateTable.events.AutoDismiss()
		else
			self.stateTable.events.AnimationComplete()
		end
	end

	function self.onDisappeared()
		if self.state.context.activated then
			if self.currentToastContent.onActivated then
				self.currentToastContent.onActivated()
			end
		elseif self.currentToastContent.onDismissed then
			self.currentToastContent.onDismissed()
		end
	end

	function self.onTouchSwipe(_, swipeDirection)
		if swipeDirection == Enum.SwipeDirection.Up then
			self.stateTable.events.ForceDismiss()
			if self.currentToastContent.onTouchSwipeUp then
				self.currentToastContent.onTouchSwipeUp()
			end
		end
	end

	function self.renderInteractiveToast(props)
		return Roact.createElement(InteractiveToast, props)
	end

	function self.renderInformativeToast(props)
		return Roact.createElement(InformativeToast, props)
	end

	function self.setContext(_, _, value)
		return value
	end

	function self.updateToastContent()
		if self.currentToastContent ~= self.props.toastContent then
			self.currentToastContent = self.props.toastContent
			if self.props.show then
				self.stateTable.events.ForceAppear({ activated = false })
			end
		end
	end

	local disappeared = AnimationState.Disappeared
	self.state = {
		currentState = disappeared,
		context = { activated = false },
	}

	local text = string.format("Animated(%s)", tostring(self))
	self.stateTable = StateTable.new(text, disappeared, {}, {
		[AnimationState.Appearing] = {
			AnimationComplete = { nextState = AnimationState.Appeared, action = self.onAppeared },
			AutoDismiss = { nextState = AnimationState.Disappearing, action = self.onAppeared },
			ContentChanged = { nextState = AnimationState.Disappearing },
			ForceDismiss = { nextState = AnimationState.Disappearing },
		},
		[AnimationState.Appeared] = {
			Activated = { nextState = AnimationState.Disappearing, action = self.setContext },
			AutoDismiss = { nextState = AnimationState.Disappearing },
			ContentChanged = { nextState = AnimationState.Disappearing },
			ForceDismiss = { nextState = AnimationState.Disappearing },
		},
		[AnimationState.Disappearing] = {
			AnimationComplete = { nextState = AnimationState.Disappeared, action = self.onDisappeared },
		},
		[AnimationState.Disappeared] = {
			ContentChanged = { nextState = AnimationState.Appearing, action = self.updateToastContent },
			ForceAppear = { nextState = AnimationState.Appearing, action = self.setContext },
		},
	})

	self.stateTable:onStateChange(function(p, currentState, context)
		if self.isMounted and p ~= currentState then
			self:setState({
				currentState = currentState,
				context = context,
			})
		end
	end)
end

function Toast:isShowing(): boolean
	return self.state.currentState == AnimationState.Appearing or self.state.currentState == AnimationState.Appeared
end

function Toast:render()
	local onActivated = self.currentToastContent.onActivated
	local swipeUpDismiss = self.currentToastContent.swipeUpDismiss
	if swipeUpDismiss == nil then
		swipeUpDismiss = true
	end
	return Roact.createElement(SlidingContainer, {
		show = self:isShowing(),
		layoutOrder = self.props.layoutOrder,
		onComplete = self.onComplete,
		slidingDirection = SlidingDirection.Down,
		springOptions = self.props.springOptions,
	}, {
		ToastContainer = Roact.createElement(ToastContainer, {
			anchorPoint = self.props.anchorPoint,
			buttonText = self.currentToastContent.buttonText,
			position = self.props.position,
			size = self.props.size,

			iconColorStyle = self.currentToastContent.iconColorStyle,
			iconImage = self.currentToastContent.iconImage,
			iconSize = self.currentToastContent.iconSize,
			iconChildren = self.currentToastContent.iconChildren,
			onActivated = onActivated and self.onActivated,
			onTouchSwipe = swipeUpDismiss and self.onTouchSwipe,
			renderToast = onActivated and self.renderInteractiveToast or self.renderInformativeToast,
			toastSubtitle = self.currentToastContent.toastSubtitle,
			toastTitle = self.currentToastContent.toastTitle,
			buttonType = self.currentToastContent.buttonType,
		}),
	})
end

function Toast:didMount()
	self.isMounted = true
	if self.props.show then
		self.stateTable.events.ForceAppear({ activated = false })
	end
end

function Toast:willUnmount()
	self.isMounted = false
end

function Toast:didUpdate(p, p2)
	if p.show ~= self.props.show then
		if self.props.show then
			self.stateTable.events.ForceAppear({ activated = false })
		else
			self.stateTable.events.ForceDismiss()
		end
	end
	if not toastContentEqual(p.toastContent, self.props.toastContent) then
		self.stateTable.events.ContentChanged({ activated = false })
	end

	if p2.currentState ~= self.state.currentState and self.state.currentState == AnimationState.Disappeared then
		self.updateToastContent()
	end
end

return Toast