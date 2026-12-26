local function readAQSummaryNumber(dict, key: string, p: string, p2: number?, p3: number?): number?
	local number = tonumber(dict[key])
	if number == nil or number ~= number then
		error(`{p}: {key} is not a number: {tostring(dict[key])}`)
	end
	if p2 ~= nil and number < p2 or p3 ~= nil and number > p3 then
		error(`{p}: {key} is outside [{p2}, {p3}]: {tostring(dict[key])}`)
	end
	return number
end

return readAQSummaryNumber