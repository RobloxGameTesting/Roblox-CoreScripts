local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function SearchNoResults(props)
	local localization = useLocalization({ noChatFound = "Feature.Chat.Label.NoChatFound" })
	local tokens = useTokens()
	local udim = UDim.new(0, tokens.Padding.Large)

	return React.createElement(View, {
		tag = "col align-x-center align-y-center gap-small size-full",
		padding = {
			top = UDim.new(0, (props.topPadding or 0) + tokens.Padding.Large),
			bottom = udim,
			left = udim,
			right = udim,
		},
	}, {
		SearchNoResultsMessage = React.createElement(Text, {
			tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-center content-default",
			Text = localization.noChatFound,
		}),
	})
end

return SearchNoResults