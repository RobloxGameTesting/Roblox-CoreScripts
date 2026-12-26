local ContentProvider = game:GetService("ContentProvider")

local defineFastFlag = game:DefineFastFlag("BuildExperienceConfigurableProductionTemplatePlaceId", false)

local defineFastString = game:DefineFastString("BuildExperienceProductionTemplatePlaceId", "95206881")

local v = {
	sitetest3 = 70389767,
	sitetest1 = 75308808508742,
	production = defineFastFlag and tonumber(defineFastString) or 95206881,
}

local function getDefaultTemplatePlaceId()
	local success, result = pcall(function()
		return ContentProvider.BaseUrl
	end)
	local result2 = if success and typeof(result) == "string" then result else ""
	if string.find(result2, "sitetest3", 1, true) then
		return v.sitetest3
	elseif string.find(result2, "sitetest1", 1, true) then
		return v.sitetest1
	end
	return v.production
end

return getDefaultTemplatePlaceId