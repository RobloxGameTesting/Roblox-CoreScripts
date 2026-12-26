local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local function findPostOutcomeRecord(items, correlationId: string)
	local flag = false
	for _, item in items do
		if item.correlationId == correlationId then
			return item, true
		end
		if item.correlationId ~= nil then
			flag = true
		end
	end
	if flag then
		return nil, false
	end

	local foundItem
	local count = 0
	local foundItem2
	local count2 = 0
	for _, item in items do
		if item.status ~= "Moderated" then
			if item.publishedMoment ~= nil then
				foundItem2 = item
				count2 += 1
			else
				foundItem = item
				count += 1
			end
		end
	end
	if count == 1 then
		return foundItem, false
	elseif count == 0 and count2 == 1 then
		return foundItem2, false
	end
	return nil, false
end

return findPostOutcomeRecord