local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local CreatorCreditPageView = require(script.Parent.CreatorCreditPageView)
local DailyLimitBottomSheet = require(script.Parent.DailyLimitBottomSheet)
local useCreatorCreditPageViewModel = require(script.Parent.useCreatorCreditPageViewModel)

local function CreatorCreditPageContainer(_)
	local creatorCreditPageViewModel = useCreatorCreditPageViewModel()
	return React.createElement(React.Fragment, nil, {
		Page = React.createElement(CreatorCreditPageView, creatorCreditPageViewModel.pageProps),
		LimitSheet = React.createElement(DailyLimitBottomSheet, creatorCreditPageViewModel.limitSheetProps),
	})
end

return CreatorCreditPageContainer