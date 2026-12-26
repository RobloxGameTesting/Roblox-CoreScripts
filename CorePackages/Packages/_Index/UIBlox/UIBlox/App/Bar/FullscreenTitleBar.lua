local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Roact = require(parent4.Roact)
local Otter = require(parent4.Otter)
local t = require(parent4.t)

local IconButton = require(parent2.Button.IconButton)
local Images = require(parent2.ImageSet.Images)
local IconSize = require(parent2.ImageSet.Enum.IconSize)
local getIconSize = require(parent2.ImageSet.getIconSize)
local ControlState = require(parent4.UIBlox.Core.Control.Enum.ControlState)
local withStyle = require(parent3.Core.Style.withStyle)
local ThreeSectionBar = require(parent3.Core.Bar.ThreeSectionBar)

local lerp = require(parent4.UIBlox.Utility.lerp)
local divideTransparency = require(parent4.UIBlox.Utility.divideTransparency)

local udim = UDim2.new(0, 0, 0, -88)
local udim_2 = UDim2.fromOffset(0, 0)

local v = { frequency = 5 }

local FullscreenTitleBar = Roact.PureComponent:extend("FullscreenTitleBar")

FullscreenTitleBar.validateProps = t.strictInterface({
	title = t.string,

	isTriggered = t.optional(t.boolean),

	onDisappear = t.optional(t.callback),

	onHover = t.optional(t.callback),

	exitFullscreen = t.optional(t.callback),

	closeRoblox = t.optional(t.callback),
})

function FullscreenTitleBar:init()
	local v = if self.props.isTriggered then 1 else 0
	local v2
	self.progress, v2 = Roact.createBinding(v)

	self.exitControlState, self.setExitControlState = Roact.createBinding(ControlState.Default)
	self.closeControlState, self.setCloseControlState = Roact.createBinding(ControlState.Default)

	self.titleBarPosition = self.progress:map(function(alpha)
		return udim:lerp(udim_2, alpha)
	end)

	self.progressMotor = Otter.createSingleMotor(v)
	self.progressMotor:onStep(v2)
end

function FullscreenTitleBar:render()
	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		local backgroundUIDefault = theme.BackgroundUIDefault
		local textEmphasis = theme.TextEmphasis

		local header2 = font.Header2
		local textSize = header2.RelativeSize * font.BaseSize

		local backgroundTransparency = self.progress:map(function(value)
			local transparency = backgroundUIDefault.Transparency
			return lerp(1, transparency, value)
		end)

		local iconTransparency = Roact.joinBindings({
			progress = self.progress,
			controlState = self.exitControlState,
		}):map(function(value)
			local transparency = theme.ContextualPrimaryDefault.Transparency
			local v = if value.controlState == ControlState.Pressed then 2 else 1
			return lerp(1, divideTransparency(transparency, v), value.progress)
		end)

		local iconTransparency2 = Roact.joinBindings({
			progress = self.progress,
			controlState = self.closeControlState,
		}):map(function(value)
			local transparency = theme.ContextualPrimaryDefault.Transparency
			local v = if value.controlState == ControlState.Pressed then 2 else 1
			return lerp(1, divideTransparency(transparency, v), value.progress)
		end)

		local textTransparency = self.progress:map(function(value)
			local transparency = textEmphasis.Transparency
			return lerp(1, transparency, value)
		end)

		local function renderCenterText()
			return Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(header2.Font),
				Size = UDim2.new(1, 0, 0, textSize),
				Text = self.props.title,
				TextColor3 = textEmphasis.Color,
				TextSize = textSize,
				TextTransparency = textTransparency,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = false,
			})
		end

		local function renderRightButtons()
			return Roact.createFragment({
				ExitButton = Roact.createElement(IconButton, {
					icon = Images["icons/actions/previewShrink"],
					iconSize = IconSize.Medium,
					iconTransparency = iconTransparency,
					onActivated = self.props.exitFullscreen,
					layoutOrder = 1,
					onStateChanged = function(_, exitControlState)
						self.setExitControlState(exitControlState)
					end,
				}),
				CloseButton = Roact.createElement(IconButton, {
					icon = Images["icons/navigation/close"],
					iconSize = IconSize.Medium,
					iconTransparency = iconTransparency2,
					onActivated = self.props.closeRoblox,
					layoutOrder = 2,
					onStateChanged = function(_, closeControlState)
						self.setCloseControlState(closeControlState)
					end,
				}),
			})
		end

		local function renderMirrorButtons()
			local iconSize = getIconSize(IconSize.Medium)
			return Roact.createFragment({
				First = Roact.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(iconSize, iconSize),
				}),
				Second = Roact.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(iconSize, iconSize),
				}),
			})
		end

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = self.titleBarPosition,
			Size = UDim2.new(1, 0, 0, 88),
		}, {
			BarFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.new(1, 0, 0, 64),
				[Roact.Event.MouseLeave] = self.props.onDisappear,
				[Roact.Event.MouseEnter] = self.props.onHover,
			}, {
				ThreeSectionBar = Roact.createElement(ThreeSectionBar, {
					BackgroundColor3 = backgroundUIDefault.Color,
					BackgroundTransparency = backgroundTransparency,
					barHeight = 64,
					marginLeft = 20,
					contentPaddingLeft = UDim.new(0, 12),
					renderLeft = renderMirrorButtons,
					renderCenter = renderCenterText,
					marginRight = 20,
					contentPaddingRight = UDim.new(0, 12),
					renderRight = renderRightButtons,
				}),
			}),
			ShadowFrame = Roact.createElement("Frame", {
				BackgroundTransparency = backgroundUIDefault.Transparency,
				BackgroundColor3 = backgroundUIDefault.Color,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, 64),
				Size = UDim2.new(1, 0, 0, 24),
			}, {
				UIGradient = Roact.createElement("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
						ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.75),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
		})
	end)
end

function FullscreenTitleBar:didMount()
	self.progressMotor:start()
end

function FullscreenTitleBar:didUpdate(p, _)
	if p.isTriggered ~= self.props.isTriggered then
		local v2 = if self.props.isTriggered then 1 else 0
		self.progressMotor:setGoal(Otter.spring(v2, v))
	end
end

function FullscreenTitleBar:willUnmount()
	self.progressMotor:destroy()
end

return FullscreenTitleBar