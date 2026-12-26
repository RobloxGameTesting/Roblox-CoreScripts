local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)

local RatingBadgeView = require(script.Parent.RatingBadgeView)

local function toIcon(minimizedIconVariant)
	local contentId = if type(minimizedIconVariant) == "table" then minimizedIconVariant.contentId else nil
	local aspectRatio = if type(minimizedIconVariant) == "table" then minimizedIconVariant.aspectRatio else nil
	if type(contentId) == "string" and contentId ~= "" and type(aspectRatio) == "number" and aspectRatio > 0 then
		return { image = contentId, aspectRatio = aspectRatio }
	end
	return nil
end

local function appendStrings(list, strings)
	if type(strings) ~= "table" then
		return
	end
	for _, str in strings do
		if type(str) == "string" and str ~= "" then
			table.insert(list, str)
		end
	end
end

local function getRatingBadgeContent(data, separator: string)
	local rating = if data then data.rating else nil
	if not data or type(rating) ~= "string" or rating == "" then
		return nil
	end
	local list = {}
	appendStrings(list, data.localizedDescriptorStrings)
	local iarc = data.iarc
	appendStrings(list, if type(iarc) == "table" then iarc.interactiveElementsStrings else nil)
	return {
		title = rating,
		description = if #list > 0 then table.concat(list, separator) else nil,
		icon = toIcon(data.minimizedIconVariant),
	}
end

return getRatingBadgeContent