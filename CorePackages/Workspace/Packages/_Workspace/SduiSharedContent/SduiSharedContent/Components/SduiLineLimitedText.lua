local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local TextSize = require(parent.TextSize)
local getPreferredTextSizeLineBudget = require(parent.SduiSharedUtilities).getPreferredTextSizeLineBudget

local SduiText = require(script.Parent.SduiText)

local useTokens = Foundation.Hooks.useTokens

local function SduiLineLimitedText(props)
	local tokens = useTokens()
	local signalState = SignalsReact.useSignalState(function(p)
		return TextSize.getTextSizeStore(p).getTextSizeOffset(p)
	end)

	local maxLines = math.max(props.maxLines or 1, 1)
	local fontStyle = props.fontStyle or tokens.Typography.BodyMedium

	local sum = maxLines * fontStyle.FontSize * fontStyle.LineHeight
		+ getPreferredTextSizeLineBudget(signalState, maxLines)
	local v = if props.size then props.size.X else UDim.new(1, 0)

	return React.createElement(
		SduiText,
		Cryo.Dictionary.join(props, {
			automaticSize = Cryo.None,
			maxLines = Cryo.None,
			size = UDim2.new(v, UDim.new(0, math.ceil(sum))),
			textWrapped = if props.textWrapped ~= nil then props.textWrapped else maxLines > 1,
			textTruncate = if props.textTruncate ~= nil then props.textTruncate else Enum.TextTruncate.SplitWord,
		})
	)
end

return SduiLineLimitedText