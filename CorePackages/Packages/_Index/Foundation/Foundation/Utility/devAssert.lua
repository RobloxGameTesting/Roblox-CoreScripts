local function devAssert(condition, message: string)
	if _G.__DEV__ == true then
		assert(condition, message)
	end
end

return devAssert