local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local ProfileWrapperContext = require(script.Parent.ProfileWrapperContext)
local React = require(parent.React)

local function useProfileWrapperContext()
	return React.useContext(ProfileWrapperContext)
end

return useProfileWrapperContext