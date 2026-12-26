local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local MyCreationsFilterView = require(script.Parent.MyCreationsFilterView)
local useMyCreationsFilterViewModel = require(script.Parent.useMyCreationsFilterViewModel)

local function MyCreationsFilterContainer(p)
	local myCreationsFilterViewModel = useMyCreationsFilterViewModel(p)
	return React.createElement(MyCreationsFilterView, myCreationsFilterViewModel)
end

return MyCreationsFilterContainer