local TopicContentsRodux = script:FindFirstAncestor("TopicContentsRodux")
local parent = TopicContentsRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator
local DiscoveryTypes = require(parent.DiscoveryTypes)

return makeActionCreator(script.Name, function(topicKey: string, topicContents, isAppend: boolean?)
	return {
		topicKey = topicKey,
		topicContents = topicContents,
		isAppend = isAppend,
	}
end)