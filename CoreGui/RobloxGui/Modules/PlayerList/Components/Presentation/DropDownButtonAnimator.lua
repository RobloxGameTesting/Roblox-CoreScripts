local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local Otter = require(CorePackages.Packages.Otter)

local parent = script.Parent.Parent
local connection = parent.Connection
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local DropDownButton = require(script.Parent.DropDownButton)

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local options2 = {
	dampingRatio = 1,
	frequency = 4,
}

local DropDownButtonAnimator = Roact.PureComponent:extend("DropDownAnimator")

DropDownButtonAnimator.validateProps = t.strictInterface({
	text = t.string,
	icon = t.union(t.string, t.table),
	lastButton = t.boolean,
	layoutOrder = t.integer,
	onActivated = t.callback,
	forceShowOptions = t.boolean,
	selectedPlayer = t.optional(t.instanceIsA("Player")),
	onDecline = t.optional(t.callback),
	onDismiss = t.optional(t.callback),
})

function DropDownButtonAnimator:init()
	self.state = {
		lastButtonProps = nil,
		onDeclineCalled = nil,
		onActivatedCalled = nil,
		overlayPercentage = 0,
	}

	self.currentButtonPosition, self.updateCurrentButtonPosition = Roact.createBinding(UDim2.new(0, 0, 0, 0))
	self.lastButtonPosition, self.updateLastButtonPosition = Roact.createBinding(UDim2.new(0, 0, 0, 0))

	self.positionMotor = Otter.createSingleMotor(0)
	self.positionMotor:onStep(function(xScale)
		self.updateCurrentButtonPosition(UDim2.new(xScale, 0, 0, 0))
		if self.animatingRight then
			self.updateLastButtonPosition(UDim2.new(xScale + 1, 0, 0, 0))
		else
			self.updateLastButtonPosition(UDim2.new(xScale - 1, 0, 0, 0))
		end
	end)
	self.positionMotor:onComplete(function(p)
		if p == 0 then
			self:setState({
				lastButtonProps = Roact.None,
				onDeclineCalled = Roact.None,
				onActivatedCalled = Roact.None,
			})
		end
	end)

	self.overlayMotor = Otter.createSingleMotor(0)
	self.overlayMotor:onStep(function(overlayPercentage)
		self:setState({ overlayPercentage = overlayPercentage })
	end)
	self.overlayMotor:onComplete(function(p)
		if p == 1 then
			self.positionMotor:setGoal(Otter.spring(0, options))
		end
	end)
end

function DropDownButtonAnimator:getButtonProps(props, flag)
	local buttonProps = {}
	buttonProps.text = props.text
	buttonProps.icon = props.icon
	buttonProps.lastButton = props.lastButton
	buttonProps.forceShowOptions = props.forceShowOptions
	buttonProps.onDismiss = props.onDismiss

	if self.state.lastButtonProps ~= nil then
		if flag then
			buttonProps.animatingAccept = self.state.onActivatedCalled
			buttonProps.animatingDecline = self.state.onDeclineCalled
			buttonProps.animatingPercentage = self.state.overlayPercentage
		end
	else
		if props.onActivated and (props.onDecline or self.props.forceShowOptions) then
			function buttonProps.onActivated()
				self:setState({
					onActivatedCalled = true,
					onDeclineCalled = false,
				})
				props.onActivated()
			end
		elseif props.onActivated then
			buttonProps.onActivated = props.onActivated
		end
		if props.onDecline then
			function buttonProps.onDecline()
				self:setState({
					onActivatedCalled = false,
					onDeclineCalled = true,
				})
				props.onDecline()
			end
		end
	end

	return buttonProps
end

function DropDownButtonAnimator:render()
	return WithLayoutValues(function(p)
		local children = {}

		children.CurrentButtonContainer = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = self.currentButtonPosition,
			BackgroundTransparency = 1,
		}, {
			DropDownButton = Roact.createElement(DropDownButton, self:getButtonProps(self.props)),
		})

		if self.state.lastButtonProps then
			children.LastButtonContainer = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = self.lastButtonPosition,
				BackgroundTransparency = 1,
			}, {
				DropDownButton = Roact.createElement(
					DropDownButton,
					self:getButtonProps(self.state.lastButtonProps, true)
				),
			})
		end

		return Roact.createElement("Frame", {
			ZIndex = 2,
			Size = UDim2.new(1, 0, 0, p.DropDownButtonSizeY),
			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,
		}, children)
	end)
end

function DropDownButtonAnimator:didUpdate(lastButtonProps, _)
	local flag = self.props.text ~= lastButtonProps.text
	local hasOnDecline = lastButtonProps.onDecline ~= nil or self.props.forceShowOptions
	local onDeclineCalled = self.state.onDeclineCalled or self.state.onActivatedCalled

	if flag and hasOnDecline and onDeclineCalled then
		if self.state.onActivatedCalled and not self.props.forceShowOptions then
			self.animatingRight = true
			self.positionMotor:setGoal(Otter.instant(-1))
		else
			self.animatingRight = false
			self.positionMotor:setGoal(Otter.instant(1))
		end
		self.overlayMotor:setGoal(Otter.instant(0))
		self.positionMotor:step(0)
		self.overlayMotor:step(0)

		self:setState({ lastButtonProps = lastButtonProps })
		self.overlayMotor:setGoal(Otter.spring(1, options2))
	end

	if self.props.selectedPlayer ~= lastButtonProps.selectedPlayer then
		self.positionMotor:setGoal(Otter.instant(0))
		self.overlayMotor:setGoal(Otter.instant(0))
		self.positionMotor:step(0)
		self.overlayMotor:step(0)

		self:setState({ lastButtonProps = Roact.None })
	end
end

function DropDownButtonAnimator:willUnmount()
	self.positionMotor:destroy()
	self.positionMotor = nil
	self.overlayMotor:destroy()
	self.overlayMotor = nil
end

return DropDownButtonAnimator