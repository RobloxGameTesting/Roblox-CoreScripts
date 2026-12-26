local v = {
	["catalog/sponsored-items"] = "avatar_experience_sponsored_items",
	["marketplace-widgets/v1/widgets?requestId"] = "avatar_experience_marketplace_widgets",
	["v3/outfits"] = "avatar_experience_outfits",
	["catalog/items/details"] = "avatar_experience_item_details",
	["recommendations/user-inventory"] = "avatar_experience_recommended_user_inventory",
	["v1/purchases/products"] = "avatar_experience_purchase_product",
	["autocomplete-avatar/v2/suggest"] = "avatar_experience_auto_complete",
	["topic/get-topics"] = "avatar_experience_get_topics",
	["widgets/search"] = "avatar_experience_widget_search",
	["widgets/hydrate"] = "avatar_experience_widget_hydrate",
	["marketplace-widgets/v1/pills"] = "avatar_experience_catalog_categories",
}

local GreenlistedEndpointsForLogging = {}

function GreenlistedEndpointsForLogging:isSuccessStatusCode(p: number): boolean
	return p >= 200 and p < 300
end

function GreenlistedEndpointsForLogging.getMatchingName(text: string, p: number)
	local matchingName
	local text2 = tostring(p)
	local text3 = GreenlistedEndpointsForLogging:isSuccessStatusCode(p) and "api_success_" or "api_error_"

	for pattern, v2 in v do
		if string.find(text, pattern, 1, true) then
			matchingName = text3 .. v2 .. "_" .. text2
			break
		end
	end
	return matchingName
end

function GreenlistedEndpointsForLogging.sendStatusCodeCounter(text: string, p: number, object)
	if not object then
		object = game:GetService("RbxAnalyticsService")
	end
	local matchingName = GreenlistedEndpointsForLogging.getMatchingName(text, p)
	if matchingName and object then
		object:ReportCounter(matchingName, 1)
	end
end

return GreenlistedEndpointsForLogging