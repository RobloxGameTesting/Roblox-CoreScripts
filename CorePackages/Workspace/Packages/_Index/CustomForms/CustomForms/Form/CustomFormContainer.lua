local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent
local React = require(parent.React)

local CustomFormView = require(script.Parent.CustomFormView)
local CustomFormSelection = require(script.Parent.CustomFormSelection)
local useCustomFormViewModel = require(script.Parent.useCustomFormViewModel)

local function CustomFormBody(p)
	local customFormViewModel = useCustomFormViewModel(p)
	return React.createElement(CustomFormView, customFormViewModel)
end

local function CustomFormContainer(props)
	local clone = table.clone(props)

	clone.key = `{CustomFormSelection.draftKey(props.definition)}:{props.response ~= nil}`
	return React.createElement(CustomFormBody, clone)
end

return React.memo(CustomFormContainer)