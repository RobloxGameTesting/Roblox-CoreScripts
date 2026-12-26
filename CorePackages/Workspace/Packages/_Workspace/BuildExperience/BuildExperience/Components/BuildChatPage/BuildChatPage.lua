local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper

local BuildChatPageView = require(script.Parent.BuildChatPageView)
local useBuildChatPageViewModel = require(script.Parent.useBuildChatPageViewModel)
local ChatCardEmphasisProvider = require(BuildExperience.Components.Chat.ChatCardEmphasis.ChatCardEmphasisProvider)
local FFlagBuildChatIXPExposure = require(BuildExperience.Flags.FFlagBuildChatIXPExposure)
local FStringBuildChatIXPLayer = require(BuildExperience.Flags.FStringBuildChatIXPLayer)

local function BuildChatPage(p)
	local buildChatPageViewModel = useBuildChatPageViewModel(p)
	if FFlagBuildChatIXPExposure then
		React.useEffect(function()
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringBuildChatIXPLayer)
		end, {})
	end
	return React.createElement(
		ChatCardEmphasisProvider,
		nil,
		React.createElement(BuildChatPageView, buildChatPageViewModel)
	)
end

return BuildChatPage