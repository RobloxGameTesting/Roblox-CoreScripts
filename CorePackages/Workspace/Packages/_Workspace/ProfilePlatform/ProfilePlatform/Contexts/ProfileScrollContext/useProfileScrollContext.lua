local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local ProfileScrollContext = require(script.Parent.ProfileScrollContext)

local function useProfileScrollContext()
	return React.useContext(ProfileScrollContext)
end

return useProfileScrollContext