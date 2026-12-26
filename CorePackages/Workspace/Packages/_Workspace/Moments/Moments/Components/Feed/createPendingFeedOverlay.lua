local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local MomentsTypes = require(parent.MomentsTypes)
local FeedTypes = require(script.Parent.FeedTypes)

local function matches(moment, published): boolean -- 1 equivalent call inferred from this helper
	if published == nil then
		return false
	end
	local feedItemId = published.recommendationMetadata.feedItemId
	return moment.momentId == published.momentId
		or feedItemId ~= nil and feedItemId ~= "" and moment.recommendationMetadata.feedItemId == feedItemId
end

local function createPendingFeedOverlay()
	local valuesByKey = {}
	local v = {}

	local function update(p, list)
		local flag = false
		v = p
		for _, v2 in v do
			local moment = v2.moment
			local value = valuesByKey[moment.momentId]
			if value == nil then
				value = { retired = false, admitted = false }
				valuesByKey[moment.momentId] = value
				flag = true
			end
			if v2.publishedMoment ~= nil then
				value.published = v2.publishedMoment
			end
		end

		for _, value in valuesByKey do
			if value.published ~= nil and table.find(list, value.published.momentId) ~= nil then
				value.retired = true
			end
		end
		return flag
	end

	local function identity(p)
		if p.kind ~= "moment" then
			return nil
		end
		for momentId, value in valuesByKey do
			if p.moment.momentId == momentId or matches(p.moment, value.published) then -- inferred equivalent call
				return momentId
			end
		end
		return p.moment.momentId
	end

	local function retireMissing(items)
		local set = {}
		for _, item in items do
			local identity2 = identity(item)
			if identity2 ~= nil then
				set[identity2] = true
			end
		end
		for k, value in valuesByKey do
			if value.admitted and not set[k] then
				value.retired = true
			end
		end
	end

	local function merge(items)
		for _, value in valuesByKey do
			value.admitted = false
		end
		local momentIdSet = {}
		for _, v2 in v do
			local moment = v2.moment
			momentIdSet[moment.momentId] = true
		end
		local momentIdSet2 = {}
		for _, item in items do
			local momentId = identity(item)
			if momentId ~= nil then
				momentIdSet2[momentId] = true
				local value = valuesByKey[momentId]
				if value ~= nil and item.kind == "moment" and item.moment.momentId ~= momentId then
					value.published = item.moment
				end
			end
		end
		local list = {}
		local set = {}
		local function append(p) -- 3 equivalent calls inferred from this helper
			local identity2 = identity(p)
			if identity2 ~= nil then
				if set[identity2] then
					return
				end
				set[identity2] = true
			end
			table.insert(list, p)
		end

		for _, v2 in v do
			local moment = v2.moment
			local momentId = moment.momentId
			local value = valuesByKey[momentId]
			if not momentIdSet2[momentId] and not value.retired then
				append({ kind = "moment", moment = value.published or moment }) -- inferred equivalent call
				value.admitted = true
			end
		end
		for _, item in items do
			local momentId = identity(item)
			local value = if momentId ~= nil then valuesByKey[momentId] else nil
			if value ~= nil and item.kind == "moment" then
				if not value.retired and (momentIdSet[momentId] or item.moment.momentId ~= momentId) then
					local published = value.published or item.moment

					append(if published == item.moment then item else { kind = "moment", moment = published }) -- inferred equivalent call
					value.admitted = true
				end
			else
				append(item) -- inferred equivalent call
			end
		end

		return list
	end

	return { update = update, retireMissing = retireMissing, merge = merge, identity = identity }
end

return createPendingFeedOverlay