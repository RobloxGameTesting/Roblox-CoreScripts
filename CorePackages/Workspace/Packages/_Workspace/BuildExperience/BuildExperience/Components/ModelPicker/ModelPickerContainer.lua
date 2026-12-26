local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local ModelPickerTypes = require(script.Parent.ModelPickerTypes)
local ModelPickerView = require(script.Parent.ModelPickerView)
local useModelPickerViewModel = require(script.Parent.useModelPickerViewModel)

local function ModelPickerContainer(p)
	local modelPickerViewModel = useModelPickerViewModel(p)
	return React.createElement(ModelPickerView, modelPickerViewModel)
end

return ModelPickerContainer