local HelpPage = script:FindFirstAncestor("HelpPage")
local parent = HelpPage.Parent
local React = require(parent.React)

local CCLTouchHelpPageView = require(script.Parent.CCLTouchHelpPageView)
local useCCLTouchHelpPageViewModel = require(script.Parent.useCCLTouchHelpPageViewModel)

local function CCLTouchHelpPageContainer()
	local cclTouchHelpPageViewModel = useCCLTouchHelpPageViewModel()
	return React.createElement(CCLTouchHelpPageView, cclTouchHelpPageViewModel)
end

return CCLTouchHelpPageContainer