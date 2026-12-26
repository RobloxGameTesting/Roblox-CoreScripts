local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)

local FundedErrorDialogView = require(script.Parent.FundedErrorDialogView)
local useFundedErrorDialogViewModel = require(script.Parent.useFundedErrorDialogViewModel)

local function FundedErrorDialogContainer(p)
	local fundedErrorDialogViewModel = useFundedErrorDialogViewModel(p)
	return React.createElement(FundedErrorDialogView, fundedErrorDialogViewModel)
end

return FundedErrorDialogContainer