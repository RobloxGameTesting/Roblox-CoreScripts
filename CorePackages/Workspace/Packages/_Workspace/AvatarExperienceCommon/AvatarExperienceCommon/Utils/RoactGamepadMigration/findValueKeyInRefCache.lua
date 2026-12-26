local function findValueKeyInRefCache(current, items)
	for k, item in items do
		if item.current == current then
			return k
		end
	end
	return nil
end

return findValueKeyInRefCache