local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")

local Types = require(InExperienceOffers.Types)

local function getOffersForKey(dict, key: string, offerStatus)
	if dict == nil then
		return nil
	end
	local entry = dict[key]
	if entry == nil or offerStatus == nil then
		return entry
	end
	local list = {}
	for _, v in entry do
		if v.offerStatus == offerStatus then
			table.insert(list, v)
		end
	end
	return if #list > 0 then list else nil
end

return getOffersForKey