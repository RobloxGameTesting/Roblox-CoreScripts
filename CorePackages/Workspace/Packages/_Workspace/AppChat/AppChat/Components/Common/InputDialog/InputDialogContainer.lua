local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local InputDialogView = require(script.Parent.InputDialogView)
local useInputDialogViewModel = require(script.Parent.useInputDialogViewModel)

local function InputDialogContainer(input)
	local inputDialogViewModel = useInputDialogViewModel(input)
	return React.createElement(InputDialogView, inputDialogViewModel)
end

return InputDialogContainer