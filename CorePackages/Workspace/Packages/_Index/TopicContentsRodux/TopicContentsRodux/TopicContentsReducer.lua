local TopicContentsRodux = script:FindFirstAncestor("TopicContentsRodux")
local TopicContentsModel = require(TopicContentsRodux.TopicContentsModel)
local AddTopicContents = require(TopicContentsRodux.AddTopicContents)

local parent = TopicContentsRodux.Parent
local Cryo = require(parent.Cryo)
local AddTopicInfos = require(parent.TopicInfosRodux).AddTopicInfos
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function reducer(options, data)
	local options2 = options or {}

	if data.type == AddTopicInfos.name then
		local topicContentsModelsByUniqueKey = {}
		for _, topicInfo in pairs(data.topicInfos) do
			topicContentsModelsByUniqueKey[topicInfo.uniqueKey] = options2[topicInfo.uniqueKey]
				or TopicContentsModel.new()
		end
		options2 = Cryo.Dictionary.join(options2, topicContentsModelsByUniqueKey)
	elseif data.type == AddTopicContents.name then
		local topicContents = data.topicContents
		local option = options2[data.topicKey]
		if option ~= nil then
			if data.isAppend then
				topicContents.entries = Cryo.List.join(option.entries, topicContents.entries)
			end

			if topicContents.updatedTimestamp == nil then
				topicContents.updatedTimestamp = option.updatedTimestamp
			end
		end

		if topicContents.updatedTimestamp == nil then
			topicContents.updatedTimestamp = tick()
		end

		options2 = Cryo.Dictionary.join(options2, { [data.topicKey] = topicContents })
	end
	return options2
end

return {
	key = "TopicContentsKey",
	reducer = reducer,
}