local function devAssert(condition, message: string)
	if not condition then
		error(message, 2)
	end
end

return { devAssert = devAssert }