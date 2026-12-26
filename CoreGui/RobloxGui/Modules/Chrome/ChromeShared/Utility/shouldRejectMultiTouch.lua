return function(input, p): boolean
	if input == nil or p == nil then
		return false
	end
	return input.UserInputType == Enum.UserInputType.Touch and p ~= input
end