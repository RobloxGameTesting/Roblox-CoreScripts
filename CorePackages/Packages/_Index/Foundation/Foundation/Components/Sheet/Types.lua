local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Constants = require(Foundation.Constants)
local DialogSize = require(Foundation.Enums.DialogSize)
local React = require(parent.React)

return {
	nonSelectable = Constants.MODAL.DISABLE_SELECTION,
	isolatedSelectionGroup = Constants.MODAL.TRAP_FOCUS,
}