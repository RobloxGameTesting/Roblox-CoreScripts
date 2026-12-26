local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AnimatedChipGroupView = require(script.Parent.AnimatedChipGroupView)
local useAnimatedChipGroupViewModel = require(script.Parent.useAnimatedChipGroupViewModel)

local function AnimatedChipGroupContainer(p)
	local animatedChipGroupViewModel = useAnimatedChipGroupViewModel(p)
	return React.createElement(AnimatedChipGroupView, animatedChipGroupViewModel)
end

return AnimatedChipGroupContainer