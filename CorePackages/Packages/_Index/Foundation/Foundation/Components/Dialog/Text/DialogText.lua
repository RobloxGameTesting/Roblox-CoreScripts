local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)

local useDialogVariants = require(script.Parent.Parent.useDialogVariants).useDialogVariants
local useDialog = require(script.Parent.Parent.useDialog)

local function DialogText(props)
	local dialogVariants = useDialogVariants()
	local dialog = useDialog()

	return React.createElement(Text, {
		Text = props.Text,
		RichText = true,
		tag = dialogVariants.contentText.tag,
		LayoutOrder = props.LayoutOrder,
		testId = `{dialog.testId}--text`,
	})
end

return DialogText