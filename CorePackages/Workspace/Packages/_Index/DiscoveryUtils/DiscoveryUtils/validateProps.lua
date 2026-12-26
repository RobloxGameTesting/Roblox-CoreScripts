local function validateProps(callback, p)
	if _G.__DEV__ or _G.__DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		local success, result = callback(p)
		if not success then
			local message = `prop validation failed: {result}`
			error(message)
		end
	end
end

return validateProps