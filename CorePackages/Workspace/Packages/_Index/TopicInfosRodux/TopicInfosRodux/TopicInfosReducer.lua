local TopicInfosRodux = script:FindFirstAncestor("TopicInfosRodux")
local AddTopicInfos = require(TopicInfosRodux.AddTopicInfos)

local parent = TopicInfosRodux.Parent
local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function reducer(options, p)
	options = options or {}
	assert(options, "")

	if p.type == AddTopicInfos.name then
		local topicInfosByUniqueKey = {}
		for _, topicInfo in p.topicInfos do
			topicInfosByUniqueKey[topicInfo.uniqueKey] = topicInfo
		end
		options = Cryo.Dictionary.join(options, topicInfosByUniqueKey)
	end

	return options
end

return {
	key = "TopicInfosKey",
	reducer = reducer,
}