local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")

local Url = require(parent.Http).Url

local FFlagAddThumbnailSelectorReport = require(parent.SharedFlags).FFlagAddThumbnailSelectorReport

local function submitReport(callback, items)
	if FFlagAddThumbnailSelectorReport and items == nil then
		items = {}
	end

	local value = { tags = {} }
	for k, item in items do
		if typeof(item) ~= "table" then
			if FFlagAddThumbnailSelectorReport then
				local text = tostring(item)
				item = text:split(",")
			else
				item = { tostring(item) }
			end
		end

		local valueList = {}
		for _, data in item do
			table.insert(valueList, { data = tostring(data) })
		end

		value.tags[k] = { valueList = valueList }
	end

	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	if not success then
		warn("Failed to encode report data")
	end
	return callback(Url.APIS_URL .. "abuse-reporting/v2/abuse-report", "POST", { postBody = result })
end

return submitReport