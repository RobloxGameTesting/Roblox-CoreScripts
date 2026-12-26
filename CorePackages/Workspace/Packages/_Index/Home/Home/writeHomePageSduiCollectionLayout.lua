local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")

local function writeHomePageSduiCollectionLayout(p)
	local json = HttpService:JSONEncode({
		itemsPerRow = p.items_per_row,
		rowsAboveFold = p.rows_above_fold,
	})

	local success, result = pcall(function()
		return AppStorageService:GetItem("HomePageSduiCollectionLayout")
	end)
	if success and result == json then
		return
	end

	pcall(function()
		AppStorageService:SetItem("HomePageSduiCollectionLayout", json)
		AppStorageService:Flush()
	end)
end

return writeHomePageSduiCollectionLayout