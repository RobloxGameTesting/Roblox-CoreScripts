local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator("SetGameDetailsPeekViewState", function(viewState)
	return { viewState = viewState }
end)