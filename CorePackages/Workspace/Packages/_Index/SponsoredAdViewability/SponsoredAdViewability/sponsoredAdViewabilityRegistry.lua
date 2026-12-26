local CollectionService = game:GetService("CollectionService")

local Constants = require(script.Parent.Constants)
local sponsoredAdViewabilityTypes = require(script.Parent.sponsoredAdViewabilityTypes)

local valuesByKey = {}

local count = 0

local function bind(instance, data)
	local isVideo = data.mediaType == "video"
	local isImage = data.mediaType == "image"
	if not isImage and not isVideo then
		return function() end
	end
	if isVideo ~= (data.videoPlaybackStateRef ~= nil) then
		return function() end
	end
	if data.isFullscreen == true and not isVideo then
		return function() end
	end
	count += 1
	local text = tostring(count)
	valuesByKey[text] = data
	instance:SetAttribute(Constants.ViewabilityTargetIdAttribute, text)
	CollectionService:AddTag(instance, Constants.CandidateTag)

	return function()
		if instance:GetAttribute(Constants.ViewabilityTargetIdAttribute) == text then
			CollectionService:RemoveTag(instance, Constants.CandidateTag)
			instance:SetAttribute(Constants.ViewabilityTargetIdAttribute, nil)
		end
		valuesByKey[text] = nil
	end
end

local function get(key: string)
	return valuesByKey[key]
end

local function _clear()
	for k in valuesByKey do
		valuesByKey[k] = nil
	end
end

local function _size()
	local count = 0
	for _ in valuesByKey do
		count += 1
	end
	return count
end

return {
	bind = bind,
	get = get,
	_clear = _clear,
	_size = _size,
}