local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local TurnStepList = require(script.Parent.TurnStepList)
local useTurnStepListViewModel = require(script.Parent.useTurnStepListViewModel)

local function TurnStepListContainer(props)
	local turnStepListViewModel = useTurnStepListViewModel(props)

	return React.createElement(TurnStepList, {
		LayoutOrder = props.LayoutOrder,
		rows = turnStepListViewModel.rows,
	})
end

return TurnStepListContainer