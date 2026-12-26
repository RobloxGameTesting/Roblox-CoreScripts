local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local VersionTitleDescriptionPageView = require(script.Parent.VersionTitleDescriptionPageView)
local useVersionTitleDescriptionPageViewModel = require(script.Parent.useVersionTitleDescriptionPageViewModel)

local function VersionTitleDescriptionPageContainer(p)
	local versionTitleDescriptionPageViewModel = useVersionTitleDescriptionPageViewModel(p)
	return React.createElement(VersionTitleDescriptionPageView, versionTitleDescriptionPageViewModel)
end

return VersionTitleDescriptionPageContainer