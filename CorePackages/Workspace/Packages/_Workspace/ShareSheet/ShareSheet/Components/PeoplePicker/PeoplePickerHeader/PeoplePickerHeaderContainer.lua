local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local PeoplePickerHeaderView = require(script.Parent.PeoplePickerHeaderView)
local usePeoplePickerHeaderViewModel = require(script.Parent.usePeoplePickerHeaderViewModel)

local function PeoplePickerHeaderContainer(p)
	local peoplePickerHeaderViewModel = usePeoplePickerHeaderViewModel(p)

	return React.createElement(PeoplePickerHeaderView, peoplePickerHeaderViewModel)
end

return PeoplePickerHeaderContainer