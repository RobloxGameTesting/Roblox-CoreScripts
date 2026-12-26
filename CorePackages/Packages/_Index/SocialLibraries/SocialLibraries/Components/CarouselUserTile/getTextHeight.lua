local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Text = dependencies.Text

return function(p: string, p2, p3: number)
	return Text.GetTextHeight(p, p2, p3)
end