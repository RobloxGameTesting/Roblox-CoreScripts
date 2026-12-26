local function createGetFString(p: string, p2: string)
	local success, result = pcall(function()
		game:DefineFastString(p, p2)
	end)

	if not success and result:match("The current thread cannot call") then
		return function(): string
			return p2
		end
	end

	return function()
		return game:GetFastString(p)
	end
end

return createGetFString