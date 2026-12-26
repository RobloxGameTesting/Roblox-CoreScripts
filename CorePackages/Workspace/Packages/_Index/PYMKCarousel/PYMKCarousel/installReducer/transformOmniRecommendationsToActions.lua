local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent
local dependencies = require(PYMKCarousel.dependencies)

local llama = dependencies.llama

local SocialCommon = require(parent.SocialCommon)
local OmniTypes = require(PYMKCarousel.Common.OmniTypes)
local getRecommendationsMetadata = require(script.Parent.getRecommendationsMetadata)
local ContextualInfoTypes = SocialCommon.Enums.ContextualInfoTypes

local function fn(item, treatmentType: string)
	local sorts = item.sorts or {}
	local key = llama.List.findWhere(sorts, function(sort)
		return sort.treatmentType == treatmentType
	end)
	return if key then sorts[key] else nil
end

return function(items, p, callback, callback2)
	local v = {}
	local contentType = p.contentType
	local treatmentType = p.treatmentType

	for _, item in pairs(items) do
		local recommendationsMetadata = getRecommendationsMetadata(item, contentType)
		local result = fn(item, treatmentType)
		local recommendations = if result then result.recommendations or {} else {}
		if #recommendations == 0 then
			continue
		end

		if callback2 then
			v = llama.List.push(v, callback2(result, recommendationsMetadata))
		end

		v = llama.List.reduce(recommendations, function(p, data, p2)
			local contextType = data.contentMetadata.contextType
			local id
			if contextType == ContextualInfoTypes.Contacts then
				id = data.contentStringId
			else
				id = tostring(data.contentId)
			end
			local entry = recommendationsMetadata[id]
			local contentMetadata = data.contentMetadata

			if not entry then
				return p
			end

			if callback then
				return llama.List.push(p, callback(entry, p2, contentMetadata))
			end
			return p
		end, v)
	end

	return v
end