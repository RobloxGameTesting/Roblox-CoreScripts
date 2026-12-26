local TopicInfosRodux = script:FindFirstAncestor("TopicInfosRodux")
local parent = TopicInfosRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator
local DiscoveryTypes = require(parent.DiscoveryTypes)

return makeActionCreator(script.Name, function(topicInfos)
	return { topicInfos = topicInfos }
end)