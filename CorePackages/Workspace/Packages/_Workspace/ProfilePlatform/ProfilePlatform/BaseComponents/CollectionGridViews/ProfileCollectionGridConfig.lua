local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

return {
	Constants = { DEFAULT_MAX_NUM_ROWS = 2 },
}