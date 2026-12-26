local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local useDialog = require(script.Parent.Parent.useDialog)
local useDialogVariants = require(script.Parent.Parent.useDialogVariants).useDialogVariants

local function DialogTitle(props)
	local tokens = useTokens()
	local dialog = useDialog()
	local dialogVariants = useDialogVariants()

	return React.createElement(View, {
		tag = dialogVariants.title.tag,
		LayoutOrder = Constants.MIN_LAYOUT_ORDER + 1,
		padding = {
			right = if dialog.hasHeroMedia
				then nil
				else UDim.new(0, dialogVariants.closeAffordance.offset + tokens.Size.Size_1000),
			top = if dialog.hasHeroMedia then nil else UDim.new(0, tokens.Size.Size_500),
		},
		testId = `{dialog.testId}--title`,
	}, {
		Title = React.createElement(Text, {
			tag = dialogVariants.titleText.tag,
			Text = props.text,
		}),
	})
end

return DialogTitle