local function withFlag(p, callback)
	local Game = game:SetFastFlagForTesting(p, true)
	local success, result = pcall(callback)

	game:SetFastFlagForTesting(p, Game)

	assert(success, tostring(result))
end

return withFlag