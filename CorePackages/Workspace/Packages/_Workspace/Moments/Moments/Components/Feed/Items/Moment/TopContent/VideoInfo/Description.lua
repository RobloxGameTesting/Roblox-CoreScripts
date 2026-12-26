local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Text = Foundation.Text
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens
local useSignalBinding = SignalsReact.useSignalBinding

local MomentContext = require(script.Parent.Parent.Parent.MomentContext)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)

local function Description(props)
	local tokens = useTokens()
	local moment = MomentContext.useMoment()

	local signalBinding = useSignalBinding(moment.store.getIsModerated)
	local animationRatio = moment.animationRatio

	local description = moment.store.getData(false).description
	if not description or description == "" then
		return nil
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full-0 auto-y",
		Visible = signalBinding:map(function(flag: boolean)
			return not flag
		end),
	}, {
		DescriptionText = React.createElement(Text, {
			tag = "auto-xy text-body-large text-wrap text-align-x-left text-align-y-top text-truncate-split content-emphasis",
			Text = description,
			textStyle = animationRatio:map(function(value: number)
				return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, value)
			end),
		}),
	})
end

return React.memo(Description)