local function createGetFFlag(text: string, flag: boolean?)
	local success, result = pcall(function()
		game:DefineFastFlag(text, flag or false)
	end)

	if not success and result:match("The current thread cannot call") then
		return function(): boolean
			return text:match("^Debug") == nil
		end
	end

	return function()
		return game:GetFastFlag(text)
	end
end

return createGetFFlag