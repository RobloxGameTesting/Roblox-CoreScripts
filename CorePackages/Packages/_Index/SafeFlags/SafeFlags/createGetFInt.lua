local function createGetFInt(p: string, p2: number)
	local success, result = pcall(function()
		game:DefineFastInt(p, p2)
	end)

	if not success and result:match("The current thread cannot call") then
		return function(): number
			return p2
		end
	end

	return function()
		return game:GetFastInt(p)
	end
end

return createGetFInt