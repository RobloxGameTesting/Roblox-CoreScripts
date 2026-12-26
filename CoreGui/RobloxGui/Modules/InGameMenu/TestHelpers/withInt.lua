local function withInt(p, lo, callback)
	local Game = game:SetFastIntForTesting(p, lo)
	local success, result = pcall(callback)

	game:SetFastIntForTesting(p, Game)

	if not success then
		error(result)
	end
end

return withInt