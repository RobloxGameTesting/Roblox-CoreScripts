local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local CreatorCreditBalanceChipView = require(script.Parent.CreatorCreditBalanceChipView)
local useCreatorCreditBalanceChipViewModel = require(script.Parent.useCreatorCreditBalanceChipViewModel)

local function CreatorCreditBalanceChipContainer()
	local creatorCreditBalanceChipViewModel = useCreatorCreditBalanceChipViewModel()
	return React.createElement(CreatorCreditBalanceChipView, creatorCreditBalanceChipViewModel)
end

return CreatorCreditBalanceChipContainer