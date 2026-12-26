local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local parent = script.Parent.Parent.Parent

local Constants = require(parent.Resources.Constants)
local InviteStatus = Constants.InviteStatus

local Images = UIBlox.App.ImageSet.Images

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local IconSize = Foundation.Enums.IconSize

local SendInviteButton = Roact.PureComponent:extend("SendInviteButton")

SendInviteButton.validateProps = t.strictInterface({
	onActivated = t.callback,
	animationBegun = t.callback,
	animationEnded = t.callback,
	userInviteStatus = t.optional(t.string),
})

local function linearTween(p, p2, p3) -- 6 equivalent calls inferred from this helper
	local v = (p3 - p2) / 30
	return (p - p2 / 30) / v
end

local function isBetweenFrames(count, p, p2): boolean -- 8 equivalent calls inferred from this helper
	return count >= p / 30 and count <= p2 / 30
end

local functions = {
	[InviteStatus.Pending] = function(p, p2)
		local v = math.sin(2 * math.pi * p) * 0.375 + 0.375
		p2.sendTransparency(v)
	end,
	[InviteStatus.Success] = function(p, data, callback)
		if isBetweenFrames(p, 0, 4) then -- inferred equivalent call
			local linearTween2 = linearTween(p, 0, 4) -- inferred equivalent call
			data.sendTransparency(linearTween2)
			data.successTransparency(1 - linearTween2)

			local v = 0.75 + 0.75 * (1 - linearTween2)
			data.successSize(v)
		elseif isBetweenFrames(p, 4, 9) then -- inferred equivalent call
			data.sendTransparency(1)
			data.successTransparency(0)
			local linearTween2 = linearTween(p, 4, 9) -- inferred equivalent call
			local v = 0.75 + 0.25 * linearTween2
			data.successSize(v)
		else
			data.successSize(1)
			callback()
		end
	end,
	[InviteStatus.Failed] = function(p, data, callback)
		if isBetweenFrames(p, 0, 2) then -- inferred equivalent call
			local linearTween2 = linearTween(p, 0, 4) -- inferred equivalent call
			data.sendTransparency(linearTween2)
		elseif isBetweenFrames(p, 2, 52) then -- inferred equivalent call
			data.sendTransparency(1)
		elseif isBetweenFrames(p, 52, 57) then -- inferred equivalent call
			local linearTween2 = linearTween(p, 52, 57) -- inferred equivalent call
			data.sendTransparency(1 - linearTween2)
		else
			data.sendTransparency(0)
			callback()
		end
		if isBetweenFrames(p, 0, 4) then -- inferred equivalent call
			local linearTween2 = linearTween(p, 0, 4) -- inferred equivalent call
			data.failTransparency(1 - linearTween2)
		elseif isBetweenFrames(p, 4, 42) then -- inferred equivalent call
			data.failTransparency(0)

			local v = p - 2 / 15
			local product = -0.4 * 2.71828182846 ^ (-v * 8) * math.sin(v * 40)
			data.failPos(product)
		elseif isBetweenFrames(p, 42, 47) then -- inferred equivalent call
			data.failPos(0)
			local linearTween2 = linearTween(p, 42, 47) -- inferred equivalent call
			data.failTransparency(linearTween2)
		else
			data.failTransparency(1)
		end
	end,
}

function SendInviteButton:init(p)
	local binding, sendTransparency = Roact.createBinding(0)
	local binding2, successTransparency = Roact.createBinding(1)
	local binding3, failTransparency = Roact.createBinding(1)

	local binding4, successSize = Roact.createBinding(1)
	local binding5, failPos = Roact.createBinding(0)

	self.bindings = {
		sendTransparency = binding,
		successTransparency = binding2,
		failTransparency = binding3,
		successSize = binding4:map(function(value)
			return UDim2.new(value, 0, value, 0)
		end),
		successScale = binding4,
		failPos = binding5:map(function(xScale)
			return UDim2.new(xScale, 0, 0, 0)
		end),
	}

	self.updateBindings = {
		sendTransparency = sendTransparency,
		successTransparency = successTransparency,
		failTransparency = failTransparency,
		successSize = successSize,
		failPos = failPos,
	}

	if p.userInviteStatus == InviteStatus.Success then
		successTransparency(0)
		sendTransparency(1)
	end
end

function SendInviteButton:renderWithSelectionCursor(callback)
	local props = self.props

	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				IconEmphasis = {
					Color = p.Color.Content.Emphasis.Color3,
					Transparency = p.Color.Content.Emphasis.Transparency,
				},
			},
			IconSize = p.Size.Size_800,
		}
	end, function(p)
		return Roact.createElement("TextButton", {
			Selectable = false,
			Size = UDim2.new(0, 36, 0, 36),
			BackgroundTransparency = 1,
			Text = "",
			SelectionImageObject = callback(v.InputFields),

			[Roact.Event.Activated] = function()
				local isPending = props.userInviteStatus == InviteStatus.Pending
				local isSuccess = props.userInviteStatus == InviteStatus.Success
				if not self.renderSteppedConnection and not isPending and not isSuccess then
					props.onActivated()
				end
			end,
		}, {
			SendLabel = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Icon, {
					name = IconName.PersonArrowFromBottomRight,
					variant = IconVariant.Regular,
					size = IconSize.XXLarge,
					style = self.bindings.sendTransparency:map(function(transparency)
						return { Color3 = p.Theme.IconEmphasis.Color, Transparency = transparency }
					end),
				})
				else Roact.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = Images["icons/actions/friends/friendInvite"],
					Size = UDim2.new(1, 0, 1, 0),
					ImageColor3 = p.Theme.IconEmphasis.Color,

					ImageTransparency = self.bindings.sendTransparency,
				}),
			SuccessLabel = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Icon, {
					name = IconName.CheckLarge,
					variant = IconVariant.Filled,
					size = self.bindings.successScale:map(function(value)
						return p.IconSize * value
					end),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					style = self.bindings.successTransparency:map(function(transparency)
						return { Color3 = p.Theme.IconEmphasis.Color, Transparency = transparency }
					end),
				})
				else Roact.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = Images["icons/status/success"],
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ImageColor3 = p.Theme.IconEmphasis.Color,

					ImageTransparency = self.bindings.successTransparency,
					Size = self.bindings.successSize,
				}),
			FailLabel = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Icon, {
					name = IconName.TriangleExclamation,
					variant = IconVariant.Filled,
					size = IconSize.XXLarge,
					style = self.bindings.failTransparency:map(function(transparency)
						return { Color3 = p.Theme.IconEmphasis.Color, Transparency = transparency }
					end),
					Position = self.bindings.failPos,
				})
				else Roact.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = Images["icons/status/alert"],
					Size = UDim2.new(1, 0, 1, 0),
					ImageColor3 = p.Theme.IconEmphasis.Color,

					ImageTransparency = self.bindings.failTransparency,
					Position = self.bindings.failPos,
				}),
		})
	end)
end

function SendInviteButton:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function SendInviteButton:didUpdate(p)
	if self.props.userInviteStatus and self.props.userInviteStatus ~= p.userInviteStatus then
		self:playAnimation(functions[self.props.userInviteStatus])
	end
end

function SendInviteButton:didMount()
	if self.props.userInviteStatus then
		self:playAnimation(functions[self.props.userInviteStatus])
	end
end

function SendInviteButton:playAnimation(animationFunction)
	self.animationStartTime = tick()
	self.animationFunction = animationFunction

	if not self.renderSteppedConnection then
		self.renderSteppedConnection = RunService.RenderStepped:Connect(function()
			self.animationFunction(tick() - self.animationStartTime, self.updateBindings, function()
				self:stopAnimation()
			end)
		end)
		self.props.animationBegun()
	end
end

function SendInviteButton:stopAnimation()
	if self.renderSteppedConnection then
		self.renderSteppedConnection:Disconnect()
		self.renderSteppedConnection = nil
		self.props.animationEnded()
	end
end

function SendInviteButton:willUnmount()
	self:stopAnimation()
end

return SendInviteButton