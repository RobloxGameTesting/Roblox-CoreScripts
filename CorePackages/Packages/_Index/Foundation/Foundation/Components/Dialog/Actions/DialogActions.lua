local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ButtonGroup = require(Foundation.Components.ButtonGroup)
local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local DialogSize = require(Foundation.Enums.DialogSize)
local FillBehavior = require(Foundation.Enums.FillBehavior)
local Orientation = require(Foundation.Enums.Orientation)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local withDefaults = require(Foundation.Utility.withDefaults)

local useDialogVariants = require(script.Parent.Parent.useDialogVariants).useDialogVariants
local useDialog = require(script.Parent.Parent.useDialog)

local v = { orientation = Orientation.Horizontal }

local function DialogActions(p)
	local result = withDefaults(p, v)
	local dialogVariants = useDialogVariants()
	local dialog = useDialog()

	local isSmall = dialog.responsiveSize == DialogSize.Small
	local v2 = result.orientation == Orientation.Vertical and isSmall

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = result.LayoutOrder,
		testId = `{dialog.testId}--actions`,
	}, {
		ActionsContainer = React.createElement(ButtonGroup, {
			buttons = result.actions or {},
			orientation = if v2 then Orientation.Vertical else Orientation.Horizontal,
			fillBehavior = FillBehavior.Fill,
			LayoutOrder = 1,
			testId = `{dialog.testId}--actions-container`,
		}),
		ActionsLabel = if result.label
			then React.createElement(Text, {
				Text = result.label,
				tag = dialogVariants.actionsLabel.tag,
				LayoutOrder = 2,
				testId = `{dialog.testId}--actions-label`,
			})
			else nil,
	})
end

return DialogActions