local useGetRatingDisplayByUniverseId = require(script.Parent.useGetRatingDisplayByUniverseId)

local function useGetFullRatingIcon(kind: string)
	local getRatingDisplayByUniverseId = useGetRatingDisplayByUniverseId(if kind ~= "" then kind else nil)

	local fullIconVariant
	if type(getRatingDisplayByUniverseId) == "table" then
		fullIconVariant = getRatingDisplayByUniverseId.fullIconVariant
	end
	local contentId = if type(fullIconVariant) == "table" then fullIconVariant.contentId else nil
	local aspectRatio = if type(fullIconVariant) == "table" then fullIconVariant.aspectRatio else nil
	if type(contentId) == "string" and contentId ~= "" and type(aspectRatio) == "number" and aspectRatio > 0 then
		return contentId, aspectRatio
	end
	return nil, nil
end

return useGetFullRatingIcon