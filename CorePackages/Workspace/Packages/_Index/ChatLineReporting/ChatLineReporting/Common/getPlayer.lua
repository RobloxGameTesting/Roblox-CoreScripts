local function getPlayer(items, userId: string)
	for _, item in pairs(items) do
		if item.userId == userId then
			return item
		end
	end
	return nil
end

return getPlayer