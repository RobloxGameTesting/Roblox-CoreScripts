local function getFeedScrollLimit(flag: boolean, flag2: boolean, callback)
	if flag and not flag2 then
		return nil
	end

	local result = callback()
	if result.getIsInfiniteScrollEnabled(false) then
		return nil
	end
	return (result.getMaxMomentsBeforeEndState(false))
end

return getFeedScrollLimit