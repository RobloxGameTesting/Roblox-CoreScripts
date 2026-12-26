local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local PeekViewState = require(parent.PeekView).PeekViewState

return function(p): boolean
	return p == PeekViewState.Full or p == PeekViewState.Extended
end