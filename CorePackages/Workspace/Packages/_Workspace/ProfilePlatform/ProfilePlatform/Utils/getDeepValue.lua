local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local parent = ProfilePlatform.Parent

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
return LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue