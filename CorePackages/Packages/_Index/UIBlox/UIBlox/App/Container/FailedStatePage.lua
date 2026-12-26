local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local Images = require(parent3.App.ImageSet.Images)
local EmptyState = require(parent3.App.Indicator.EmptyState)
local Button = require(parent3.App.Button.Button)
local ButtonType = require(parent3.App.Button.Enum.ButtonType)

local RenderOnFailedStyle = require(parent3.App.Loading.Enum.RenderOnFailedStyle)

local FailedStatePage = Roact.PureComponent:extend("FailedStatePage")

FailedStatePage.validateProps = t.strictInterface({
	onRetry = t.optional(t.callback),

	renderOnFailed = t.optional(RenderOnFailedStyle.isEnumValue),

	text = t.optional(t.string),
})

FailedStatePage.defaultProps = { renderOnFailed = RenderOnFailedStyle.RetryButton }

function FailedStatePage:render()
	if self.props.renderOnFailed == RenderOnFailedStyle.EmptyStatePage then
		return Roact.createElement(EmptyState, {
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			onActivated = self.props.onRetry,
			icon = Images["icons/status/noconnection_large"],
			text = self.props.text,
		})
	elseif self.props.renderOnFailed == RenderOnFailedStyle.RetryButton then
		if self.props.onRetry then
			return Roact.createElement(Button, {
				buttonType = ButtonType.Secondary,
				size = UDim2.fromOffset(44, 44),
				position = UDim2.fromScale(0.5, 0.5),
				anchorPoint = Vector2.new(0.5, 0.5),
				onActivated = self.props.onRetry,
				icon = Images["icons/common/refresh"],
			})
		end
		error("OnRetry callback empty. OnRetry needs to be a function to render the RetryButton")
	else
		error("Failed to provide proper RenderOnFailedStyle")
	end
end

return FailedStatePage