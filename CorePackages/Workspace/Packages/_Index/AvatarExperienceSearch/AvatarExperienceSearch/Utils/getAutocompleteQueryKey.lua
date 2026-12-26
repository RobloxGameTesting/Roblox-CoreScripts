local MarketplaceQueryNormalizer = require(script.Parent.MarketplaceQueryNormalizer)

local function getAutocompleteQueryKey(text: string)
	local text2 = text:gsub("￼", "")
	return MarketplaceQueryNormalizer.canonicalizeMarketplaceQuery(text2)
end

return getAutocompleteQueryKey