local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Logging = require(parent.AppCommonLib).Logging

local function resolveSduiFocusedSortContext(data)
	local selectedCategoryId = data.selectedCategoryId
	if not selectedCategoryId then
		Logging.warn(
			"resolveSduiFocusedSortContext: nil selectedCategoryId at click time "
				.. "(sortId=" .. tostring(data.sortId) .. ", route=" .. tostring(data.routeName)
				.. "); SDUI See All handoff aborted before context lookup."
		)
		return nil
	end
	local context = data.getContextForWidgetsById(data.routeName, selectedCategoryId, data.selectedSubcategoryId)
	if not context then
		Logging.warn(
			"resolveSduiFocusedSortContext: getContextForWidgetsById returned nil "
				.. "(sortId=" .. tostring(data.sortId) .. ", route=" .. tostring(data.routeName) .. ", categoryId="
				.. tostring(selectedCategoryId) .. ", subcategoryId=" .. tostring(data.selectedSubcategoryId)
				.. "); SDUI See All handoff aborted because the reader-aligned "
				.. "ContextWidgetInfo key could not be built."
		)
		return nil
	end
	return context
end

return resolveSduiFocusedSortContext