local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local PublishConfigurationContentView = require(script.Parent.PublishConfigurationContentView)
local usePublishConfigurationContentViewModel = require(script.Parent.usePublishConfigurationContentViewModel)

local function PublishConfigurationContentContainer(p)
	local publishConfigurationContentViewModel = usePublishConfigurationContentViewModel(p)
	return React.createElement(PublishConfigurationContentView, publishConfigurationContentViewModel)
end

return PublishConfigurationContentContainer