local function formatDate(object, flag: boolean?): string
	local now = DateTime.now()

	local text = object:ToLocalTime().Year > now:ToLocalTime().Year and "ll" or "ddd, MMM DD"

	if flag then
		return ("%s at %s"):format(object:FormatLocalTime(text, "en-us"), object:FormatLocalTime("LT", "en-us"))
	end
	return (("%s AT %s"):format(object:FormatLocalTime(text, "en-us"), object:FormatLocalTime("LT", "en-us"))):upper()
end

return formatDate