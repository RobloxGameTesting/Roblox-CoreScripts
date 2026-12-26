local function getCommonItemStatus(items)
	local lastItem
	for _, item in items do
		if lastItem ~= nil and item ~= lastItem then
			return nil
		end
		if lastItem == nil then
			lastItem = item
		end
	end
	return lastItem
end

return getCommonItemStatus